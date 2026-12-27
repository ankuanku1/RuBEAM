# downcase, upcase, capitalize and swapcase with an option
p "Straße ÀÉ ΑΣ İ".downcase(:fold), "ẞ ﬁ".downcase(:fold), "ÀBC".downcase(:ascii), "àbc".upcase(:ascii), "éCOLE x".capitalize(:ascii), "éCo".swapcase(:ascii)
p "ABC".downcase, "straße".upcase, :ÀB.downcase, "Ab".casecmp?("aB")
begin
  "a".upcase(:fold)
rescue ArgumentError => e
  p e.message
end
begin
  "a".downcase(:nope)
rescue ArgumentError => e
  p e.message
end
