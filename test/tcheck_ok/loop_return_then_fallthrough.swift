func f(a: Bool) -> Int {
  while a {
    return 1
  }
  return 2
}
let r = f(a: true)
