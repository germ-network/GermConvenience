# @germ-network/germ-convenience

## 0.16.1

### Patch Changes

- [#75](https://github.com/germ-network/GermConvenience/pull/75) [`d7d9436`](https://github.com/germ-network/GermConvenience/commit/d7d9436f3b2ca0147b5cf164b728154a0831d6bb) Thanks [@germ-mark-llm](https://github.com/germ-mark-llm)! - Conform `UnwrapError` to `CustomStringConvertible` and `LocalizedError` so `Optional.unwrapped` reports `"Missing value of type <TypeName>"` in logs and error descriptions instead of `"error 0"`.

## 0.16.0

### Minor Changes

- [#71](https://github.com/germ-network/GermConvenience/pull/71) [`227c506`](https://github.com/germ-network/GermConvenience/commit/227c506b30bdd80408e366c44e18eb35eb161da1) Thanks [@ThisIsMissEm](https://github.com/ThisIsMissEm)! - Add `always(_:)` alongside `enqueue(_:)` on `MockHTTPFetcher`'s `on(_:method:)` registrations, which answers every request for a url and method with the same response once any enqueued responses are used up. The most specific registration wins: a request takes its exact method's enqueued responses, then that method's `always`, and only then anything registered for `.any`. `allRequested` ignores `always` responses, since they are never used up.

  Both can be combined in one chain, e.g. to answer the first token request with a DPoP nonce challenge and every later one with a token:

  ```swift
  let fetcher = await MockHTTPFetcher()
  	// token requests:
  	.on(tokenURL, method: .post)
  	.enqueue(.success(.status(.badRequest)))
  	.on(tokenURL, method: .post)
  	.always(.success(.ok(token)))
  	// jwks requests
  	.on(jwksURL, method: .get)
  	.always(.success(.ok(jwks)))
  ```

- [#71](https://github.com/germ-network/GermConvenience/pull/71) [`b663b8b`](https://github.com/germ-network/GermConvenience/commit/b663b8b6c10f667f23e8683596fe4d5f7e0b3019) Thanks [@ThisIsMissEm](https://github.com/ThisIsMissEm)! - `MockHTTPFetcher.init(_:)` takes initial stubs, built the same way as live registrations with `.on(…).enqueue(…)` / `.always(…)`, so mocks can register default responses without an async context. Registrations made later through `on(…)` queue after them, and a later `always` replaces one given here. `MockHTTPFetcher()` still works and starts empty.

  ```swift
  let fetcher = MockHTTPFetcher([
  	.on(metadataURL, method: .get).always(.success(.ok(metadata))),
  	.on(parURL, method: .post).enqueue(.success(.ok(parBody))),
  ])
  ```

- [#70](https://github.com/germ-network/GermConvenience/pull/70) [`fc29ae3`](https://github.com/germ-network/GermConvenience/commit/fc29ae3fd5c76a5cff78aff12774e16585f9aba9) Thanks [@ThisIsMissEm](https://github.com/ThisIsMissEm)! - Breaking: the minimum platforms are now iOS 18 and macOS 15 (were iOS 15 and macOS 12), matching the packages that consume GermConvenience.

- [#70](https://github.com/germ-network/GermConvenience/pull/70) [`45430a9`](https://github.com/germ-network/GermConvenience/commit/45430a920e486b4500011c84457a1d20ddad2b21) Thanks [@ThisIsMissEm](https://github.com/ThisIsMissEm)! - Add `URLAuthority`, a normalized, comparable URL authority

  `URLAuthority(of:)` produces a `Hashable` host and port, whose `description` is the authority string (`example.com`, `example.com:8443`, `[::1]:8080`):

  - The host is lowercased, and internationalized hosts are converted to punycode.
  - Hosts that contain, or percent-decode to, a WHATWG forbidden domain code point (control characters, space, `#%/:<>?@[\]^|`) are rejected.
  - IPv6 literals are bracketed and serialized in RFC 5952 canonical form (`[0:0::1]` becomes `[::1]`); zone IDs and IPvFuture literals are rejected.
  - Hosts ending in a number are parsed as IPv4 per the WHATWG URL Standard and serialized as a dotted quad (`0x7f.1` becomes `127.0.0.1`); malformed ones are rejected.
  - The scheme's default port (80 for `http`/`ws`, 443 for `https`/`wss`) is omitted, and ports outside 0-65535 are rejected.
  - Failures throw `URLAuthority.Errors`.

  Used for the RFC 9421 `@authority` component, and for `URL.origin`.

- [#70](https://github.com/germ-network/GermConvenience/pull/70) [`45430a9`](https://github.com/germ-network/GermConvenience/commit/45430a920e486b4500011c84457a1d20ddad2b21) Thanks [@ThisIsMissEm](https://github.com/ThisIsMissEm)! - Add `URL.origin`

  The origin is the lowercased scheme plus the `URLAuthority`, e.g. `https://example.com:8443`, so equivalent spellings of a URL produce the same origin. Compared with the oauth4swift version, IPv6 hosts now keep their brackets, mixed-case schemes drop their default port, and `ws`/`wss` default ports are omitted. It throws `URLError(.unsupportedURL)` when the URL has no scheme, and rethrows `URLAuthority.Errors`.

  Moved to GermConvenience from oauth4swift, where it was used for DPoP `htu` and nonce-cache keys.

### Patch Changes

- [#73](https://github.com/germ-network/GermConvenience/pull/73) [`66c27cb`](https://github.com/germ-network/GermConvenience/commit/66c27cb03db51c4e7b802945fa17150baf9ae8df) Thanks [@germ-mark](https://github.com/germ-mark)! - Refine `URLAuthority` and `URL.origin`: a relative URL takes its authority from its base, including an IPv6 one; a port too large for `Int` throws `invalidPort(Int.max)` instead of being dropped; and a host that doesn't decode to UTF-8 throws `invalidHost` instead of `missingHost`.

## 0.15.0

### Minor Changes

- [#68](https://github.com/germ-network/GermConvenience/pull/68) [`d988728`](https://github.com/germ-network/GermConvenience/commit/d98872882c3dcfa5e029f94b8dd66db3a621d3e1) Thanks [@germ-mark](https://github.com/germ-mark)! - Align public API names with Swift conventions. Migrations: `HTTPContentType.formUrlEncoded` → `.formURLEncoded`; `.formEncoded` → `.makeMultipartFormDataHeader()`; `FormParameters.asQueryItems()` → `.queryItems` and `.data` → `.encodedData`; `Optional.tryUnwrap` → `.unwrapped` / `unwrap(or:)`; `LazyResource.lazyValue(isolation:)` → `.value(isolation:)`; `Array.expectOne()` / `expectOneOrLess()` → `.singleElement()` / `.singleElementIfAny()`; `HTTPResponseError.code` → `.statusCode`; `HTTPDataResponse.success(code:)` → `success(statusCode:)`; `RFC9421.SignedRequest.base` → `.signatureBase`; and `DeleteFuse.test()` → `.checkNotDeleting()`. Deprecated aliases remain for one release where practical.

## 0.14.0

### Minor Changes

- [#66](https://github.com/germ-network/GermConvenience/pull/66) [`d9997fc`](https://github.com/germ-network/GermConvenience/commit/d9997fcb1fc402ebd56592bd0bb9a4492b4694bf) Thanks [@germ-mark](https://github.com/germ-mark)! - Add `RedirectRefusingHTTPFetcher`, an `HTTPFetcher` refinement for fetchers that return a 3xx as the response instead of following it, so a caller that depends on that can require it in its signature. `GermConvenienceURLSession` adds `ManualRedirectFetcher`, a conformer backed by `URLSession.manualRedirect()`, and `MockHTTPFetcher` conforms. `URLSession.manualRedirect()` is unchanged.

## 0.13.0

### Minor Changes

- [#64](https://github.com/germ-network/GermConvenience/pull/64) [`52d451c`](https://github.com/germ-network/GermConvenience/commit/52d451c4e9a2992b81fa082306c8f4e121d5ef8e) Thanks [@germ-mark](https://github.com/germ-mark)! - Split URLSession conformers into their own target so non-Apple platforms can depend on the fetcher-based API.

  `GermConvenienceHTTP` now holds only the portable API (`HTTPFetcher`, `HTTPStreamFetcher`, `WebSocketConnecting` and its connection/message/error types, `BundledHTTPRequest`, `HTTPDataResponse`, `HTTPResponseError`, `RetryingHTTPFetcher`). It no longer depends on `HTTPTypesFoundation` and nothing in it imports FoundationNetworking, so depending on it alone never links `libFoundationNetworking` on Android.

  Breaking: the following moved to a new `GermConvenienceURLSession` product, and a consumer that used any of them must add that product to its target dependencies and `import GermConvenienceURLSession`:

  - `URLSession: HTTPFetcher` and `URLSession: HTTPStreamFetcher`
  - `URLSession.manualRedirect()`
  - `URLSession.firstLine(request:)`
  - `URLSessionWebSocketConnecting`

  Their signatures are unchanged.

  Breaking: the minimum `swift-http-types` is now `1.5.0` (was `1.0.0`), the first release with `HTTPRequest.url` and `HTTPRequest(method:url:headerFields:)` in core `HTTPTypes` rather than `HTTPTypesFoundation`.

## 0.12.0

### Minor Changes

- [#61](https://github.com/germ-network/GermConvenience/pull/61) [`672a020`](https://github.com/germ-network/GermConvenience/commit/672a020e427f0fadb63fbd329a29bf4c53571029) Thanks [@germ-mark](https://github.com/germ-mark)! - Fix two issues in `GermConvenienceHTTP`.

  Off Apple, `firstLine(request:)` created a `URLSession` per call and never invalidated it, leaking the session and its delegate, and never cancelled the underlying data task once the caller stopped reading — so a caller that only wanted the first line still downloaded the whole body. Now invalidates the session right after creating the task, and cancels the task if the stream is dropped before it finishes on its own.

  `URLSessionWebSocketConnecting.connect` hard-coded a 15-second handshake timeout. `init` now takes a defaulted `handshakeTimeout: TimeInterval` (default 15, matching prior behavior) so a caller — most usefully a test — can widen it.

- [#63](https://github.com/germ-network/GermConvenience/pull/63) [`0adb233`](https://github.com/germ-network/GermConvenience/commit/0adb233af9df2ae118f37e1447f8e82112fa5873) Thanks [@germ-mark](https://github.com/germ-mark)! - Add three opt-in library products of general-purpose helpers. None is part of the base `GermConvenience` product, so an existing consumer's own build is unaffected until it adds and imports one — though resolving this release does add a new `swift-log` package dependency (`from: "1.12.0"`) to every consumer's resolved graph, because SwiftPM resolves every package dependency a manifest declares, even ones only used by products the consumer doesn't import. This is lockfile churn, not a break, for every known consumer of this package — but a consumer that caps its own `swift-log` requirement below 1.12.0 will fail to resolve this release.

  - `GermConvenienceUtilities` (no extra dependency): `Array.expectOne()` / `expectOneOrLess()`; `Data.debugPrefix`; and `DeleteFuse`, a guard that fails further work with `DeletionError.alreadyDeleting` once a delete has begun. (Does not include `Encodable.encoded`/`Data.decoded()` — the JSON round-trip pair, unlike these, is dropped rather than carried over: `decoded()`'s generic return type is inferred purely from calling context, a real type-inference footgun in practice, and JSON itself isn't the intended long-term wire/storage format here.)
  - `GermConvenienceCrypto` (swift-crypto): `Digest.bytes` / `Digest.data`.
  - `GermConvenienceLogging` (swift-log, `from: "1.12.0"`, linked only by this product): `Logger.logError(_:context:)`, which passes the error to the handler structurally (`LogEvent.error`) rather than flattening it into the message, and attributes the line to the caller.

## 0.11.0

### Minor Changes

- [#60](https://github.com/germ-network/GermConvenience/pull/60) [`e7b3d0c`](https://github.com/germ-network/GermConvenience/commit/e7b3d0c70caafb1817a2563dcdc6a5b8f0163de3) Thanks [@germ-mark](https://github.com/germ-mark)! - Add `RetryingHTTPFetcher`, an `HTTPFetcher` decorator that retries idempotent
  (GET/HEAD) requests around 429 rate limiting, transient network errors, and
  5xx responses, with bounded exponential backoff and a per-attempt timeout.
  Available on iOS 16 / macOS 13 / tvOS 16 / watchOS 9 and newer.

### Patch Changes

- [#57](https://github.com/germ-network/GermConvenience/pull/57) [`870e1e7`](https://github.com/germ-network/GermConvenience/commit/870e1e7ed80fef98fdc91a1b35e11621af5ed91c) Thanks [@germ-mark](https://github.com/germ-mark)! - Fix two Linux/Android-only bugs in `GermConvenienceHTTP`.

  `URLSession.manualRedirect()` followed redirects instead of refusing them there — its delegate relied on the `async` form of the redirect method, which swift-corelibs-foundation's `FoundationNetworking` never calls. Now refuses (the returned 3xx has an empty body there; status and headers are unaffected). Darwin was never affected (its importer treats the async and completion-handler forms as the same selector).

  `URLSessionWebSocketConnecting.connect` never returned on Linux/Android, on success as much as on failure — corelibs only dispatches WebSocket lifecycle callbacks to a _session_ delegate, and `connect` was only ever setting a _task_ delegate there. Now completes; a non-101 handshake response fails with `WebSocketConnectError.handshakeFailed(status:)`, and `connect` honours task cancellation instead of hanging past it. Off Apple, the `URLSession` passed to `URLSessionWebSocketConnecting.init` now contributes its configuration only, not its delegate. Darwin behaviour is unchanged except that cancelling now actually ends a pending `connect`.

- [#59](https://github.com/germ-network/GermConvenience/pull/59) [`1e911d3`](https://github.com/germ-network/GermConvenience/commit/1e911d3677406768f813de137fcce4487238f615) Thanks [@germ-mark](https://github.com/germ-mark)! - Fix `URLSession.streamingData(for:)` (`HTTPStreamFetcher`) never returning on Linux/Android, and dropping the request body on every platform.

  Off Apple, `streamingData` relied on the `async` form of `URLSessionDataDelegate`'s response-delivery method, which swift-corelibs-foundation's `FoundationNetworking` never calls — the response side never resolved once any response arrived (a transport failure before any response came back did still surface). Now uses the completion-handler form corelibs actually dispatches, and a 3xx with no usable `Location` (which corelibs never delivers to that callback) is recovered from the completed task instead of hanging. Cancelling a pending `streamingData` call now ends it off Apple too, surfacing as `URLError(.cancelled)`, matching Darwin.

  Separately, `request.body` was silently discarded by `streamingData` on every platform, Apple included — now attached as `httpBody`. Consumers that stream a request body through `streamingData(for:)` need this version to actually send it.

## 0.10.0

### Minor Changes

- [#55](https://github.com/germ-network/GermConvenience/pull/55) [`f907c90`](https://github.com/germ-network/GermConvenience/commit/f907c9018dd4c2f0110ab5f1f37c7c53fa0ae6ca) Thanks [@germ-mark](https://github.com/germ-mark)! - Widen the `swift-crypto` dependency to `from: "5.0.0"`.

  Part of the org-wide move to swift-crypto 5 (its span-based API is already
  adopted by `swift-secret-bytes`). Builds and the full test suite pass against
  5.0.0 unchanged.

## 0.9.0

### Minor Changes

- [#53](https://github.com/germ-network/GermConvenience/pull/53) [`222d9b2`](https://github.com/germ-network/GermConvenience/commit/222d9b2e727b87f0fda47c7d9e2095dae6ff887b) Thanks [@germ-mark](https://github.com/germ-mark)! - Un-gate `URLSessionWebSocketConnecting` / `URLSessionWebSocketConnection` off Apple. corelibs Foundation's `FoundationNetworking` implements `URLSessionWebSocketTask` and `URLSessionWebSocketDelegate`, so the URLSession-backed conformer now compiles on Linux and Android instead of being Darwin-only. The `WebSocketConnecting` seam is unchanged: a consumer that prefers its own transport (e.g. OkHttp on Android) still supplies its own conformer.

## 0.8.0

### Minor Changes

- [#51](https://github.com/germ-network/GermConvenience/pull/51) [`86b5151`](https://github.com/germ-network/GermConvenience/commit/86b5151e0890ca915b91eb5a9e835b09a9a25996) Thanks [@germ-mark](https://github.com/germ-mark)! - Split the HTTPTypes/URLSession helpers into a new `GermConvenienceHTTP` product so the base `GermConvenience` (`tryUnwrap`, form encoding, `HTTPContentType`, etc.) carries no swift-http-types dependency. BREAKING for consumers of the HTTP fetchers / WebSocket helpers: add the `GermConvenienceHTTP` product and `import GermConvenienceHTTP` (base-convenience consumers are unaffected).

## 0.7.0

### Minor Changes

- [#48](https://github.com/germ-network/GermConvenience/pull/48) [`d27b746`](https://github.com/germ-network/GermConvenience/commit/d27b746e3a2fdf4025b06389b1c631b168db67e6) Thanks [@germ-mark](https://github.com/germ-mark)! - Add `GermCBOR`, a canonical (RFC 8949 §4.2.1) CBOR value-model encoder/decoder for the COSE (RFC 9052) profile — integer/text-keyed maps, arrays, byte/text strings, bool, null; no tags, floats, bignums, or indefinite lengths. Its own library product, Foundation-only, no dependencies. Intended for COSE key/structure encoding, not as a general-purpose CBOR codec.

## 0.6.0

### Minor Changes

- [#46](https://github.com/germ-network/GermConvenience/pull/46) [`bb5b738`](https://github.com/germ-network/GermConvenience/commit/bb5b7387d8b93d8d8abf6bfc416b31dd422e6d9d) Thanks [@germ-mark](https://github.com/germ-mark)! - Add `GermHTTPSignature`, an RFC 9421 HTTP Message Signatures request signer, as
  its own library product. `RFC9421.sign(method:url:nonce:keyid:created:body:sign:)`
  builds the covered-component set (`@method`, `@authority`, `@path`, plus `@query`
  when the URL carries one and `content-digest` when the body is non-empty), the
  signature base, and the `Signature`/`Signature-Input`/`Content-Digest` headers —
  signing via an injected closure so the caller owns the private key. Ed25519 (`alg="ed25519"`).

  Shipped as a separate target/product so that swift-crypto (used only for the
  content-digest SHA-256) stays off the base `GermConvenience` target — only a
  consumer that imports `GermHTTPSignature` links it. Byte-identity of the
  canonicalization is pinned by a known-answer vector suite.

## 0.5.0

### Minor Changes

- [#44](https://github.com/germ-network/GermConvenience/pull/44) [`724a6de`](https://github.com/germ-network/GermConvenience/commit/724a6def4d4f7366851cc230268ea3f3dc28d4e9) Thanks [@germ-mark](https://github.com/germ-mark)! - Add `WebSocketConnecting`, a WebSocket counterpart to `HTTPFetcher`/`HTTPStreamFetcher`:
  `connect(_ request: BundledHTTPRequest) async throws -> any WebSocketConnection`, with
  `WebSocketConnection.receive()/send(_:)/close()` and a `WebSocketMessage` enum of
  `.binary(Data)`/`.text(String)` — RFC 6455 / OkHttp frame naming, matching the shipped
  germ-atproto-pmr-client. Failures split
  into `WebSocketConnectError.handshakeFailed(status:)` (server responded, no upgrade) and
  `.transportFailed(any Error)` (no response at all — DNS/TLS/refused TCP), carrying the
  underlying error rather than discarding it.

  Additive; no existing API changes.

  A `#if canImport(Darwin)`-gated `URLSessionWebSocketConnecting` conformer ships alongside
  the protocol. The gate is architectural, not a capability gap — corelibs Foundation does
  support `URLSessionWebSocketTask` — the transport mechanism deliberately stays platform-side
  (a consumer supplies OkHttp on Android). The conformer always refuses redirects and sets a
  15s handshake timeout.

  No mock ships this pass — deferred until a consumer needs one. The Darwin conformer is
  compile-verified and exercised only by real usage: `URLProtocol` cannot intercept a
  WebSocket upgrade, so its handshake/receive path is not unit-testable with the stub trick
  the rest of this package's fetchers use.

## 0.4.0

### Minor Changes

- [#41](https://github.com/germ-network/GermConvenience/pull/41) [`f9d424c`](https://github.com/germ-network/GermConvenience/commit/f9d424c1e5484f9cf7279f46bf32763ee80befc6) Thanks [@germ-mark](https://github.com/germ-mark)! - Add `HTTPStreamFetcher`, a public streaming counterpart to `HTTPFetcher`:
  `URLSession.streamingData(for:) -> (response: HTTPResponse, bytes:
AsyncThrowingStream<Data, Error>)`, response known before any body byte, same
  contract `URLSession.bytes(for:)` already gives on Apple. Additive — no
  signature change to `HTTPFetcher` itself, so an existing conformer that only
  implements `data(for:)` is unaffected.

  On Apple, delegates to `bytes(for:)` and re-batches into `Data` chunks. On
  Linux/Android, where corelibs Foundation has no `bytes(for:)`, a
  `URLSessionDataDelegate` recovers the response and body from delegate
  callbacks directly, reusing the caller's `URLSessionConfiguration` rather than
  a hardcoded default.

  Verified: the Apple path is tested against a real `URLSession` conformance
  (not a mock) via a `URLProtocol` stub — response delivery, byte-identical
  round-trip across multiple chunks, non-2xx delivered rather than thrown, and
  empty-body completion. The round-trip test is mutation-verified: corrupting
  the byte-accumulation loop makes it fail. The Linux/Android delegate path
  compiles (confirmed by forcing that branch to type-check on this machine) but
  is not runtime-tested here — needs real Linux/Android CI to prove the
  response-then-body delegate ordering holds in practice.

## 0.3.0

### Minor Changes

- [#38](https://github.com/germ-network/GermConvenience/pull/38) [`83f028d`](https://github.com/germ-network/GermConvenience/commit/83f028dd6a9e86146839734b916448c054ffc33c) Thanks [@germ-mark](https://github.com/germ-mark)! - Make BundledHTTPRequest's init checks hold, and add Equatable

  **Source-breaking — callers that mutate a `BundledHTTPRequest` must migrate.**
  `request` and `body` are no longer publicly settable, so the checks in `init`
  cannot be undone after construction. Previously a caller could assign a body onto
  a `.get`, or flip the method of one that had a body, and reach a state `init`
  rejects. Code that assigned header fields in place:

  ```swift
  var output = request
  output.request.headerFields[.authorization] = value
  ```

  becomes:

  ```swift
  let output = request.settingHeader(value, for: .authorization)
  ```

  SwiftPM's `from:` is `upToNextMajor`, so `minor` does not gate this for consumers
  already on 0.x — oauth4swift is the only one that mutates, and needs its companion
  change released in step.

  - `init` rejects a url `HTTPRequest` cannot represent (`urn:`, `mailto:`) with the
    new `HTTPRequestError.unrepresentableURL`, rather than building a request whose
    `url` is nil, which could never be sent and compared equal to every other url of
    that shape
  - the `missingScheme` path no longer `assert(false)`s before throwing, so it
    surfaces the error in debug builds instead of trapping
  - `BundledHTTPRequest` and `HTTPRequestError` are now `Equatable`

### Patch Changes

- [#32](https://github.com/germ-network/GermConvenience/pull/32) [`edbedaf`](https://github.com/germ-network/GermConvenience/commit/edbedaf33518588dd835a5c4b807e69087022546) Thanks [@ThisIsMissEm](https://github.com/ThisIsMissEm)! - Add GermConvenienceMocks library

  This provides us with a way to assert things for testing HTTPFetcher in oauth4swift.

  - FormParameters+Parsing: init(parsing:) extensions for Data, URLComponents, and [URLQueryItem]
  - MockHTTPFetcher: method-aware HTTP mock with per-URL handler queues, exact-to-any fallback, and request logging
  - HTTPResponseError: Equatable conformance to support error matching in tests

  `BundledHTTPRequest`'s Equatable conformance moved to the type itself in [#38](https://github.com/germ-network/GermConvenience/issues/38), so the
  copy this branch carried in GermConvenienceMocks is gone - it would otherwise have
  been a duplicate that silently shadowed the owner's.

- [#32](https://github.com/germ-network/GermConvenience/pull/32) [`46c6bce`](https://github.com/germ-network/GermConvenience/commit/46c6bcef3d0b85b55041bb90656ac330420a1350) Thanks [@ThisIsMissEm](https://github.com/ThisIsMissEm)! - Correctly throw on head requests sent with a body

- [#35](https://github.com/germ-network/GermConvenience/pull/35) [`cf1ca2d`](https://github.com/germ-network/GermConvenience/commit/cf1ca2d4a665a97f85615a453f3dc17a5a5b9e04) Thanks [@germ-mark](https://github.com/germ-mark)! - Add `ErrorResult.get(mapError:)` and `HTTPDataResponse.expectSuccess(orError:mapError:)`

  - `get(mapError:)` returns the decoded result or throws a mapped error, replacing the
    switch callers were hand-rolling
  - `expectSuccess(orError:mapError:)` for endpoints such as token revocation that return
    no success body. Lifted from oauth4swift

- [#34](https://github.com/germ-network/GermConvenience/pull/34) [`2ac42e1`](https://github.com/germ-network/GermConvenience/commit/2ac42e1a4d6084960d19d151f2b1a4edda523996) Thanks [@germ-mark](https://github.com/germ-mark)! - Fix `HTTPDataResponse.success` error handling

  `success(decodeResult:orError:)` and `success(code:decodeResult:orError:)` wrapped
  the status check and the result decode in one `do`, so a successful response whose
  body failed to decode was retried as an error body — returning a bogus `.error` for a
  2xx, or masking the real `DecodingError` with one about the error type. The status now
  selects the branch and decode failures propagate.

  A failure response whose body does not decode as the error type now throws
  `HTTPResponseError.unsuccessful`, preserving the status code and raw bytes, instead of
  a bare `DecodingError`.

  Every failure path in this module now reports `HTTPResponseError.unsuccessful`.
  `expectSuccess()` previously reported `.unsuccessfulString` whenever the body happened
  to be UTF-8, so the two differed for the same response, and an empty body arrived as
  `.unsuccessfulString(code, "")`. `.unsuccessfulString` remains in the enum for existing
  callers but is no longer thrown from here; read the body through the new `bodyString`
  accessor, which works on either case. `code` is also new.

## 0.2.4

### Patch Changes

- [#30](https://github.com/germ-network/GermConvenience/pull/30) [`bcb848f`](https://github.com/germ-network/GermConvenience/commit/bcb848f4f253fc3892583bb475e8386bffae71bd) Thanks [@germ-mark](https://github.com/germ-mark)! - enable successful android build

## 0.2.3

### Patch Changes

- [#28](https://github.com/germ-network/GermConvenience/pull/28) [`015721c`](https://github.com/germ-network/GermConvenience/commit/015721c745ae9622dd9085f52df398f4181c917e) Thanks [@germ-mark](https://github.com/germ-mark)! - restore firstline

## 0.2.2

### Patch Changes

- [#26](https://github.com/germ-network/GermConvenience/pull/26) [`7a1ccd4`](https://github.com/germ-network/GermConvenience/commit/7a1ccd47229e2c1f52f2f2a5c461157766c818d6) Thanks [@germ-mark](https://github.com/germ-mark)! - restore deleted urlscheme

## 0.2.1

### Patch Changes

- [#24](https://github.com/germ-network/GermConvenience/pull/24) [`770cc01`](https://github.com/germ-network/GermConvenience/commit/770cc01a876783dcb98551d02243696f6ab342eb) Thanks [@germ-mark](https://github.com/germ-mark)! - fix merge issue with renamed folder

## 0.2.0

### Minor Changes

- [#22](https://github.com/germ-network/GermConvenience/pull/22) [`0df31ef`](https://github.com/germ-network/GermConvenience/commit/0df31ef2f548e06eb0abb5e652ae49380b5679fb) Thanks [@germ-mark](https://github.com/germ-mark)! - consolidate on a single BundledHTTPRequest initializer that protects against a runtime crash

### Patch Changes

- [#22](https://github.com/germ-network/GermConvenience/pull/22) [`8e9ce21`](https://github.com/germ-network/GermConvenience/commit/8e9ce216aadb82b336cfcde655d3bab37a453398) Thanks [@germ-mark](https://github.com/germ-mark)! - remove base64url, recommend importing swift-libp2p/swift-bases instead

## 0.1.5

### Patch Changes

- [#20](https://github.com/germ-network/GermConvenience/pull/20) [`ed5fcf6`](https://github.com/germ-network/GermConvenience/commit/ed5fcf6b256d1184f8f8a4451ac6070570786eed) Thanks [@germ-mark](https://github.com/germ-mark)! - workaround linker issue with a firstline method

## 0.1.4

### Patch Changes

- [#17](https://github.com/germ-network/GermConvenience/pull/17) [`9410f02`](https://github.com/germ-network/GermConvenience/commit/9410f02441c5028818c2ae02600d3ffde379a3dd) Thanks [@germ-mark](https://github.com/germ-mark)! - public base64URLEncodedBytes method

## 0.1.3

### Patch Changes

- [#14](https://github.com/germ-network/GermConvenience/pull/14) [`e7c4b3f`](https://github.com/germ-network/GermConvenience/commit/e7c4b3f8ef1ef5ffc61dcb658abdfd175d08e721) Thanks [@ThisIsMissEm](https://github.com/ThisIsMissEm)! - Move LazyResource from OAuth4Swift to GermConvenience

## 0.1.2

### Patch Changes

- [#12](https://github.com/germ-network/GermConvenience/pull/12) [`03f45e6`](https://github.com/germ-network/GermConvenience/commit/03f45e66d776ef1301a49b0b83c52a25dcd7b646) Thanks [@ThisIsMissEm](https://github.com/ThisIsMissEm)! - Add a FormParameters struct for handling form data

- [#8](https://github.com/germ-network/GermConvenience/pull/8) [`bf741d4`](https://github.com/germ-network/GermConvenience/commit/bf741d4f57d28b90fb76b6ccecd0b112e02a9f91) Thanks [@nnabeyang](https://github.com/nnabeyang)! - Improve HTTPDataResponse debug visibility for better error diagnosis

## 0.1.1

### Patch Changes

- [#4](https://github.com/germ-network/GermConvenience/pull/4) [`50e0ccf`](https://github.com/germ-network/GermConvenience/commit/50e0ccf42f7fd9315b76acdb6882770f797f3f85) Thanks [@germ-mark](https://github.com/germ-mark)! - add content types for any and none

## 0.1.0

### Minor Changes

- [#1](https://github.com/germ-network/GermConvenience/pull/1) [`3d2e37d`](https://github.com/germ-network/GermConvenience/commit/3d2e37d1d4968104a8c6263f88a10079a1b9c465) Thanks [@germ-mark](https://github.com/germ-mark)! - Adopt swift-http-types

  - Changes our signature of `HTTPFetcher` from `data(for: URLRequest) async throws -> HTTPDataResponse` to ` data(for: BundledHTTPRequest) async throws -> HTTPDataResponse`
    - `BundledHTTPRequest` bundles swift-http-types HTTPRequest with an optional HTTP body.
  - Adds HTTPContentType defined values
