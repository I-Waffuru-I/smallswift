func pick(a: Bool) -> Int {
  if a {
    return 1
  } else {
    return 2
  }
}
print(pick(a: true))
print(pick(a: false))
