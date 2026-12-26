func outer() {
  func inner() -> Int {
    return 5
  }
  print(inner())
}
outer()
