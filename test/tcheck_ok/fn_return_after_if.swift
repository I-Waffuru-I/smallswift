func clamp(n: Int) -> Int {
  if n > 10 {
    return 10
  }
  return n
}
let r = clamp(n: 50)
