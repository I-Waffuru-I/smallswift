func fact(n: Int) -> Int {
  if n <= 1 {
    return 1
  }
  return n * fact(n: n - 1)
}
print(fact(n: 5))
