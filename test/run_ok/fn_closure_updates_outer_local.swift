func outer() -> Int {
  var n = 0
  func inc() {
    n = n + 1
  }
  inc()
  inc()
  return n
}
print(outer())
