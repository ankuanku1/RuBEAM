def inner = Regexp.last_match
def inner2 = $~
def inner3 = $1
def inner4
  if Regexp.last_match then "yes" else "no" end
end
def inner5(s)
  s.sub!(/b/, "") if s.include?("b")
  Regexp.last_match
end
"abc" =~ /(b)/
p inner, inner2, inner3, inner4, inner5(+"xx"), inner5(+"xb"), $~, $1
p Regexp.last_match(1), [1].map { $1 }, [1].map { inner3 }
