func fact(n: Int) -> Int {
  if n <= 1 {
    return 1
  }
  return n * fact(n: n - 1)
}
let r = fact(n: 5)
