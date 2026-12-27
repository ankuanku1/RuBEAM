defmodule RuBEAM.Compiler.NoMacros do
  @moduledoc """
  What the VM asks for a module that isn't there, in the processes that compile
  a program's classes (their `error_handler`, as Elixir's parallel compiler has
  one of its own). Elixir asks the class it's compiling for its macros at each
  call of the class's own functions. The class isn't loaded until it's compiled,
  so each time the VM looked for it along the whole code path, one process at a
  time. It has none.
  """
  def undefined_function(m, :__info__, [:macros] = args) do
    case Atom.to_string(m) do
      "Elixir.RuBEAM.Prog." <> _ -> []
      _ -> :error_handler.undefined_function(m, :__info__, args)
    end
  end

  def undefined_function(m, f, args), do: :error_handler.undefined_function(m, f, args)
  def undefined_lambda(m, f, args), do: :error_handler.undefined_lambda(m, f, args)
end
