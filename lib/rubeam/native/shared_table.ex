defmodule RuBEAM.Native.SharedTable do
  @moduledoc """
  RuBEAM::SharedHash (shims/rubeam/shared.rb): `{{id, :key, k}, n, v}` for each key,
  and `{{id, :order, n}, k}` to go through them as they were added. For what's
  written often, which persistent_term (SharedMap) isn't for.
  """
  def new, do: (RuBEAM.Native.SharedMap.start_table(__MODULE__); {:shared_table, make_ref()})

  def get({:shared_table, id}, k) do
    case :ets.lookup(__MODULE__, {id, :key, k}) do
      [{_, _, v}] -> v
      [] -> nil
    end
  end

  def key?({:shared_table, id}, k), do: :ets.member(__MODULE__, {id, :key, k})

  def put({:shared_table, id}, k, v) do
    RuBEAM.Holder.share_out(v)

    if not :ets.update_element(__MODULE__, {id, :key, k}, {3, v}) do
      n = :erlang.unique_integer([:monotonic])
      if :ets.insert_new(__MODULE__, {{id, :key, k}, n, v}),
        do: :ets.insert(__MODULE__, {{id, :order, n}, k}),
        # (another process added it just now: the last one stays)
        else: :ets.update_element(__MODULE__, {id, :key, k}, {3, v})
    end

    v
  end

  def delete({:shared_table, id}, k) do
    case :ets.take(__MODULE__, {id, :key, k}) do
      [{_, n, v}] -> (:ets.delete(__MODULE__, {id, :order, n}); v)
      [] -> nil
    end
  end

  def keys({:shared_table, id}), do: :ets.select(__MODULE__, [{{{id, :order, :_}, :"$1"}, [], [:"$1"]}])
  def size({:shared_table, id}), do: :ets.select_count(__MODULE__, [{{{id, :order, :_}, :_}, [], [true]}])
  def clear(t), do: (Enum.each(keys(t), &delete(t, &1)); nil)
end
