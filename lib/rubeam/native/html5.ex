defmodule RuBEAM.Native.HTML5 do
  @moduledoc """
  Nokogiri::HTML5's parser, on lazy_html's NIF: lexbor, which follows the HTML
  standard's algorithm, as gumbo does in Nokogiri. What a sanitizer reads must
  be what a browser builds, so this isn't the tolerant parser of
  `RuBEAM.Native.HTML`.

  Trees come out as `{:text, binary}`, `{:comment, binary}` and
  `{name, attrs, children, namespace}`: nil for HTML's own elements, `"svg"` or
  `"math"` for theirs. lazy_html's trees don't say, and the standard's rules do
  (`within/3`), but for one place: an `mglyph` or a `malignmark` in an `mtext`
  is MathML's, or HTML's when a table's markup put it there. What stands in a
  `<style>` inside is text to one and markup to the other, which is how some get
  past a sanitizer. There lexbor's own output is asked (`foreign?/2`).
  """

  alias RuBEAM.RubyError

  @build Mix.Project.build_path()
  @so Path.join([@build, "lib", "lazy_html", "priv", "liblazy_html.so"])
  @beam Path.join([@build, "lib", "lazy_html", "ebin", "Elixir.LazyHTML.NIF.beam"])
  @external_resource @so
  @external_resource @beam
  @so_bin File.read!(@so)
  @beam_bin File.read!(@beam)

  defp nif!, do: RuBEAM.Native.Carried.load!(:lazy_html, LazyHTML.NIF, "liblazy_html.so", @so_bin, @beam_bin)

  # Nokogiri's own limits
  @max_depth 400
  @max_attributes 400

  @doc "-> {doctype's name or nil, trees}"
  def parse_document(src, depth, attributes) do
    src = valid(src)
    {doctype(src), parse(:from_document, src, depth, attributes)}
  end

  # Contexts whose markup the standard reads in another way than <body>'s, the
  # one lazy_html has: read as <body>'s it would be another tree.
  @other ~w(html select table thead tbody tfoot tr caption colgroup frameset title textarea style script xmp iframe noembed noframes plaintext template)

  @doc "The nodes of markup inside an element of that name (`body` when there's none) and namespace"
  def parse_fragment(src, context \\ "body", ns \\ nil, depth \\ nil, attributes \\ nil) do
    if ns != nil or context in @other do
      RubyError.raise!(
        "NotImplementedError",
        "Nokogiri::HTML5 can't parse markup inside <#{context}> under RuBEAM yet: give markup to an element around it, or build the nodes with create_element"
      )
    end

    parse(:from_fragment, valid(src), depth, attributes)
  end

  defp valid(src), do: if(String.valid?(src), do: src, else: String.replace_invalid(src, "\uFFFD"))

  defp parse(fun, src, depth, attributes) do
    nif!()

    parsed = apply(LazyHTML.NIF, fun, [src, depth || @max_depth, nil, attributes || @max_attributes, nil])
    each(LazyHTML.NIF.to_tree(parsed, false, false), nil, {parsed, []})
  rescue
    e in [RuntimeError, ArgumentError, ErlangError] ->
      message = Exception.message(e)

      cond do
        message =~ ":max_depth" -> RubyError.raise!("ArgumentError", "Document tree depth limit exceeded")
        message =~ ":max_attributes" -> RubyError.raise!("ArgumentError", "Attributes per element limit exceeded")
        true -> reraise e, __STACKTRACE__
      end
  end

  # `parent`: the namespace its children are in, when they don't start another.
  # `at`: what lexbor made, and the way to this node in it, from the last step up
  defp tree(text, _, _) when is_binary(text), do: {:text, text}
  defp tree({:comment, _} = c, _, _), do: c

  defp tree({name, attrs, kids} = node, parent, at) do
    ns =
      cond do
        parent != nil and parent != {:math, :text} -> parent
        name in ["svg", "math"] -> name
        parent == {:math, :text} and name in ["mglyph", "malignmark"] and foreign?(node, at) -> "math"
        true -> nil
      end

    {name, attrs, each(kids, within(ns, name, attrs), at), ns}
  end

  defp each(nodes, parent, {parsed, path}) do
    nodes
    |> Enum.with_index()
    |> Enum.map(fn {n, i} -> tree(n, if(parent == :annotation, do: annotated(n), else: parent), {parsed, [i | path]}) end)
  end

  # Markup that ends MathML can only be in an HTML element. Else a <style>'s (or
  # the like's) text says it, written as it is or escaped. With neither, the two
  # are written alike.
  @ends_foreign ~w(b big blockquote body br center code dd div dl dt em embed h1 h2 h3 h4 h5 h6 head hr i img li listing menu meta nobr ol p pre ruby s small span strong strike sub sup table tt u ul var)
  @raw ~w(style script xmp iframe noembed noframes plaintext)

  defp foreign?({_, _, kids}, {parsed, path}), do: foreign_kids?(kids, parsed, path) != false

  defp foreign_kids?(kids, parsed, path) do
    kids
    |> Enum.with_index()
    |> Enum.find_value(fn {kid, i} ->
      case kid do
        {n, _, _} when n in @ends_foreign -> {:is, false}
        {n, _, [text]} when n in @raw and is_binary(text) -> if text =~ ~r/[&<>\x{A0}]/u, do: {:is, not written_raw?(parsed, [i | path], text)}
        # (another tree of its own, or read the same way in either)
        {n, _, _} when n in ["svg", "math"] -> nil
        {_, _, below} -> with v when v != nil <- foreign_kids?(below, parsed, [i | path]), do: {:is, v}
        _ -> nil
      end
    end)
    |> then(&if(&1 != nil, do: elem(&1, 1)))
  end

  defp written_raw?(parsed, path, text) do
    # (the first step is among the top nodes, each later one among a node's children)
    node =
      path
      |> Enum.reverse()
      |> Enum.reduce(nil, fn i, node ->
        {nodes, _} = LazyHTML.NIF.nodes(if(node, do: LazyHTML.NIF.child_nodes(node), else: parsed), 1_000_000_000)
        Enum.at(nodes, i) || unread()
      end)

    html = LazyHTML.NIF.to_html(node, false)

    cond do
      String.contains?(html, ">" <> text <> "</") -> true
      String.contains?(html, ">" <> RuBEAM.Native.XML.esc5(text) <> "</") -> false
      true -> unread()
    end
  end

  defp unread do
    RubyError.raise!("NotImplementedError", "Nokogiri::HTML5 can't tell under RuBEAM whether an <mglyph> or a <malignmark> of this markup is MathML's, so it isn't read")
  end

  # the standard's integration points: HTML again inside these
  defp within("svg", n, _) when n in ["foreignObject", "desc", "title"], do: nil
  defp within("math", n, _) when n in ["mi", "mo", "mn", "ms", "mtext"], do: {:math, :text}

  defp within("math", "annotation-xml", attrs) do
    case List.keyfind(attrs, "encoding", 0) do
      {_, e} -> if String.downcase(e) in ["text/html", "application/xhtml+xml"], do: nil, else: :annotation
      nil -> :annotation
    end
  end

  defp within(ns, _, _), do: ns

  defp annotated({"svg", _, _}), do: nil
  defp annotated(_), do: "math"

  # lazy_html leaves the doctype out. It counts where only space and comments
  # stand before it.
  defp doctype(src) do
    case Regex.run(~r/\A\x{FEFF}?(?:[ \t\r\n\f]+|<!--(?:-?>|.*?(?:--!?>|\z))|<\?[^>]*>|<!(?!doctype|--)[^>]*>|<\/[^a-z][^>]*>)*+<!doctype[ \t\r\n\f]*([^ \t\r\n\f>]*)/isu, src) do
      [_, name] -> String.downcase(name)
      nil -> nil
    end
  end
end
