func outer() -> Int {
  func inner() -> Int {
    return 5
  }
  return inner() + 1
}
print(outer())
