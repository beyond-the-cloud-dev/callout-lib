---
outline: deep
---

# Changelog

## v0.1.0 - 27-December-2026

The first version.

**Features**

- **Facades** — `Callout.Api`: one facade per external system, with the Named Credential, timeout, headers and error type that its endpoints share. See [API](/callout/api).
- **One class per endpoint** — `Callout.Endpoint`: method, path, headers, timeout, compression, client certificate and response types. See [Endpoint](/callout/endpoint).
- **Request params** — `Callout.Parameterized`: maps the caller's input to the path, query, headers and body. The body can be JSON, text, a form, binary or XML. See [Request Params](/callout/params).
- **Typed responses** — success and error bodies are deserialized into your types, or read as a map, a `Blob` or the raw `HttpResponse`. See [Response](/callout/response).
- **Error handling** — a status code of `400` or above throws `Callout.ErrorResponseException`. `muteExceptions()` returns an empty response instead. See [Response](/callout/response#callout-errorresponseexception) and [Mute Exceptions](/advanced/mute-exceptions).
- **Logging** — `Callout.Logger`: one class of your own receives failed callouts, or all of them. See [Logger](/advanced/logger).
- **Org mocks** — `Callout.OrgMockable`: mocked responses that answer in scratch orgs. See [Org Mocks](/mocking/org-mocks).
- **Test mocks** — `Callout.mock()`: mocks an endpoint in Apex tests, through [HTTP Mock Lib](https://httpmock.beyondthecloud.dev). See [Unit Tests](/mocking/unit-tests).
- **Unlocked package** — with the `btcdev` namespace. See [Installation](/installation#install-via-unlocked-package).

**Known Limitations**

- Only one `Callout.Logger` is used per org. See [Logger](/advanced/logger).
- Endpoints with the same HTTP method and start of the path share their test mocks. See [Unit Tests](/mocking/unit-tests#several-responses).
- `description()` and `requestType()` are stored, but not used yet.
