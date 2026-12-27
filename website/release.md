---
outline: deep
---

# Changelog

## v0.1.0 - 27-December-2026

The first version, in beta. The API can still change.

**Features**

- **Facades** — `Callout.Api`: one facade per external system, with the Named Credential, timeout, headers and error type that its endpoints share. See [API](/guide/api).
- **One class per endpoint** — `Callout.Endpoint`: method, path, headers, timeout, compression, client certificate and response types. See [Endpoint](/guide/endpoint) and [Endpoint Config](/guide/endpoint-config).
- **Request params** — `Callout.Parameterized`: maps the caller's input to the path, query, headers and body. The body can be JSON, text, a form, binary or XML. See [Request Params](/guide/params).
- **Typed responses** — success and error bodies are deserialized into your types, or read as a map, a `Blob` or the raw `HttpResponse`. See [Send & Response](/guide/send).
- **Error handling** — a status code of `400` or above throws `Callout.ErrorResponseException`. `muteExceptions()` returns an empty response instead. See [Error Responses](/guide/send#error-responses).
- **Logging** — `Callout.Logger`: one class of your own receives failed callouts, or all of them. See [Logging](/guide/logging).
- **Org mocks** — `Callout.OrgMockable`: mocked responses that answer in scratch orgs. See [Org Mocks](/guide/org-mocks).
- **Test mocks** — `Callout.mock()`: mocks an endpoint in Apex tests, through [HTTP Mock Lib](https://httpmock.beyondthecloud.dev). See [Unit Tests](/guide/unit-tests).
- **Unlocked package** — with the `btcdev` namespace. See [Installation](/installation#install-via-unlocked-package).

**Known Limitations**

- Only one `Callout.Logger` is used per org. See [Logging](/guide/logging#create-a-logger).
- Endpoints with the same HTTP method and start of the path share their test mocks. See [Unit Tests](/guide/unit-tests#several-responses).
- `description()` and `requestType()` are stored, but not used yet.
