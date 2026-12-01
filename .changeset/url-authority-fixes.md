---
"@germ-network/germ-convenience": patch
---

Refine `URLAuthority` and `URL.origin`: a relative URL takes its authority from its base, including an IPv6 one; a port too large for `Int` throws `invalidPort(Int.max)` instead of being dropped; and a host that doesn't decode to UTF-8 throws `invalidHost` instead of `missingHost`.
