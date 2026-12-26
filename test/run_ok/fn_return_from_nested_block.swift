func clamp(n: Int) -> Int {
  if n > 10 {
    return 10
  }
  return n
}
print(clamp(n: 50))
print(clamp(n: 3))
