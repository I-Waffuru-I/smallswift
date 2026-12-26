var i = 0
while i < 3 {
  i = i + 1
  var j = 0
  while j < 10 {
    j = j + 1
    if j == 2 {
      break
    }
  }
  print(j)
}
print(i)
