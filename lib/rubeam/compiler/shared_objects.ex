defmodule RuBEAM.Compiler.SharedObjects do
  @moduledoc """
  An object that all of a program's threads use at once, as Ruby programs write
  one: its `initialize` makes a Mutex or a Monitor, and a constant holds it.

      class ResponseCache
        INSTANCE = new
        def initialize = (@mutex = Mutex.new; @entries = {})
      end

  Under value semantics each reader of the constant, and each request, had a copy
  of its own, and what one wrote was lost. Such a class becomes a holder
  (`RuBEAM.Holder`), and the constant's object keeps its instance variables in a
  table every process reads and writes. The class's locks then have something to
  guard, and do (`RuBEAM::SharedMutex`, shims/thread.rb).

  Both are needed: an object in a constant without a lock is a value as ever, and
  one with a lock made anywhere else keeps its state in its own process.
  """
  alias RuBEAM.Compiler.Namespaces

  @locks %{"Mutex" => "RuBEAM::SharedMutex", "Thread::Mutex" => "RuBEAM::SharedMutex", "Monitor" => "RuBEAM::SharedMonitor"}

  @doc "The flattened statements (full names), with such classes and constants marked"
  def run(stmts) do
    classes = for %{"type" => "class_node", "name" => c} <- stmts, into: MapSet.new(), do: c

    sups = for %{"type" => "class_node", "name" => c, "superclass" => %{} = s} <- stmts, name = made_of(s, [c], classes), into: %{}, do: {c, name}

    own_lock =
      for %{"type" => "class_node", "name" => c, "body" => %{"body" => body}} when is_list(body) <- stmts,
          Enum.any?(body, &makes_lock?/1),
          into: MapSet.new(),
          do: c

    # (`RuBEAM::Shared`: every object of the class)
    always = for %{"type" => "class_node", "name" => c} = n <- stmts, "RuBEAM::Shared" in (n["__includes"] || []), do: c

    kept =
      for %{"type" => "constant_write_node", "name" => name, "value" => v} = w <- stmts,
          c = made(v, w["__lex"], classes), c != nil, Enum.any?(line(c, sups), &MapSet.member?(own_lock, &1)), into: %{}, do: {name, c}

    shared = for c <- always ++ Map.values(kept), into: MapSet.new(), do: c
    # (a lock a superclass makes, too)
    locks = for c <- shared, a <- line(c, sups), into: MapSet.new(), do: a

    if MapSet.size(shared) == 0, do: stmts, else: mark(stmts, kept, shared, locks)
  end

  defp makes_lock?(%{"type" => "def_node", "receiver" => nil, "name" => "initialize", "body" => body}), do: lock_ivar?(body)
  # (one that a prepended module's comes before)
  defp makes_lock?(%{"type" => "def_node", "name" => "__prepended_initialize" <> _, "body" => body}), do: lock_ivar?(body)
  defp makes_lock?(_), do: false

  defp lock_ivar?(%{"type" => "instance_variable_write_node", "value" => v}), do: lock_new(v) != nil
  defp lock_ivar?(%{"type" => "def_node"}), do: false
  defp lock_ivar?(%{} = n), do: Enum.any?(Map.values(n), &lock_ivar?/1)
  defp lock_ivar?(l) when is_list(l), do: Enum.any?(l, &lock_ivar?/1)
  defp lock_ivar?(_), do: false

  defp lock_new(%{"type" => "call_node", "name" => "new", "arguments" => nil, "receiver" => %{} = r}),
    do: @locks[String.trim_leading(Namespaces.path_name(r) || "", "::")]

  defp lock_new(_), do: nil

  # the class whose `new` a constant's value is
  defp made(%{"type" => "call_node", "name" => "new", "receiver" => nil}, [owner | _], classes),
    do: if(MapSet.member?(classes, owner), do: owner)

  defp made(%{"type" => "call_node", "name" => "new", "receiver" => %{"type" => "self_node"}} = n, lex, classes),
    do: made(%{n | "receiver" => nil}, lex, classes)

  defp made(%{"type" => "call_node", "name" => "new", "receiver" => %{} = r}, lex, classes), do: made_of(r, lex, classes)
  defp made(_, _, _), do: nil

  # a class and its superclasses
  defp line(nil, _), do: []
  defp line(c, sups), do: [c | line(sups[c], Map.delete(sups, c))]

  defp made_of(r, lex, classes) do
    case Namespaces.path_name(r) do
      nil -> nil
      "::" <> name -> if MapSet.member?(classes, name), do: name
      name -> Enum.find(Enum.map(lex || [], &(&1 && &1 <> "::" <> name)) ++ [name], &(&1 != nil and MapSet.member?(classes, &1)))
    end
  end

  defp mark(stmts, kept, shared, locks) do
    Enum.map(stmts, fn
      %{"type" => "constant_write_node", "name" => name} = w when is_map_key(kept, name) ->
        Map.put(w, "value", Map.put(w["value"], "__shared", kept[name]))

      %{"type" => "class_node", "name" => c, "body" => %{"body" => body} = b} = n when is_list(body) ->
        n = if MapSet.member?(locks, c), do: %{n | "body" => %{b | "body" => locks(body)}}, else: n
        if MapSet.member?(shared, c), do: Map.put(n, "__includes", Enum.uniq(["RuBEAM::Holder" | n["__includes"] || []])), else: n

      st ->
        st
    end)
  end

  defp const(path, line) do
    [top, name] = String.split(path, "::")
    root = %{"type" => "constant_path_node", "parent" => nil, "name" => top, "line" => line}
    %{"type" => "constant_path_node", "parent" => root, "name" => name, "line" => line}
  end

  defp locks(%{} = n) do
    case lock_new(n) do
      nil -> Map.new(n, fn {k, v} -> {k, locks(v)} end)
      lock -> %{n | "receiver" => const(lock, n["line"])}
    end
  end

  defp locks(l) when is_list(l), do: Enum.map(l, &locks/1)
  defp locks(x), do: x
end
