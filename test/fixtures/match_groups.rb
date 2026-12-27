# groups that took no part in the match are nil, the last ones too, and names keep their order
p "abc".match(/(b)/), "abc".match(/b/), "abc".match(/(b)(x)?/), "abc".match(/(?<n>b)(?<m>x)?/)
"abc" =~ /(b)/
p $~
m = "abc".match(/(b)(x)?(y)?/)
p m.to_a, m.captures, m.size, m.values_at(1, 3), m[3], m.begin(2), m.named_captures
p "abc".scan(/(b)(x)?/), "a-b".match(/(a)|(b)/).to_a, "b".match(/(a)|(b)/).to_a
"abc".gsub(/(b)(x)?/) { p $~.to_a; "" }
p "abc".match(/(?<n>b)(?<m>x)?/).to_a, "abc".match(/(?<n>b)(?<m>x)?/).named_captures
p "a1b".split(/(1)(x)?/), "a1b".split(/(x)?(1)/), "a1b".sub(/(1)(x)?/, '[\1\2]'), "a1b".partition(/1(x)?/), "a1b"[/(1)(x)?/, 2]
p "k: v" =~ /(\w): (\w)(z)?/, $3, $~.captures, $~.deconstruct, $+
p "ab ac".gsub(/a(b)?(c)?/) { [$1, $2].inspect }
p "z\nab".match(/^(a)(q)?/).to_a, "é1".match(/(?<z>1)(?<a>2)?/).names
