# character classes in character classes, and what's in both (&&)
p "in progress! é".gsub(/[\W&&[:ascii:]]+/, "_")
p "hello world".scan(/[a-z&&[^aeiou]]+/), "hello".tr("l", "L").scan(/[[a-z]&&[^h]]/)
p "ab12_-Z".scan(/[a-z[0-9]]/), "ab12_-Z".scan(/[^a-z[0-9]]/), "ab12_-Z".scan(/[[a-c][_]]+/)
p "x7f_g".scan(/[\h_]+/), "x7fg".scan(/\H/), "x7fg".scan(/[^\h]+/), "12".match?(/\A[\H]\z/), 'a\hb'.sub(/\\h/, "-")
p "abcxyz".scan(/[^a-c&&[a-z]]/), "abcxyz".scan(/[a-z&&[b-y]&&[^x]]/), "ab]c"[/[\]b]+/], "a[b"[/[\[b]+/]
p "a&b && c".scan(/[a&]/), "a&&b"[/&&/], "Été 1"[/[[:alpha:]&&[^t]]+/], "tab\there"[/[[:space:]]/], "x]y"[/[^x]+/]
p "The cat"[/(?<w>[A-Z[a-z]]+)/, :w], "k=v"[/[\w&&[^k]]/], "AbC".scan(/[a-c&&[^b]]/i)
