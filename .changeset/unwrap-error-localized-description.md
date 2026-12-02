---
"@germ-network/germ-convenience": patch
---

Conform `UnwrapError` to `CustomStringConvertible` and `LocalizedError` so `Optional.unwrapped` reports `"Missing value of type <TypeName>"` in logs and error descriptions instead of `"error 0"`.
