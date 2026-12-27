# the keys in the order asked for, each once
h = { a: 1, "b" => 2, [1] => 3, nil => 4 }
p h.slice("b", :a), h.slice(:x, nil, :a, :a), h.slice, h.slice([1], "b"), {}.slice(:a)
