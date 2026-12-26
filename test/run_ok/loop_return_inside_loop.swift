func firstOver(limit: Int) -> Int {
  var n = 0
  while true {
    n = n + 1
    if n * n > limit {
      return n
    }
  }
  return 0
}
print(firstOver(limit: 50))
