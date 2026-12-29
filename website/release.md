---
outline: deep
---

# Changelog

## v0.4.0

**Features**

- **Org mocks in sandboxes** - `mockInSandboxes()` on an endpoint lets its default org mock answer in sandboxes too. Without it, sandboxes make the real callout, as before. See [Org Mocks](/mocking/org-mocks#mockinsandboxes).
- **Named Credential without a path** - `PostOn('')` sends the request to the URL of the Named Credential as it is, for example to a webhook. See [Method and Path](/configuration/method-and-path).
- **Success and error codes** - `successCode()` and `errorCode()`, or `successCodes()` and `errorCodes()` for several, change whether a status code is a success or an error. They work on the API and on an endpoint. See [Status Codes](/configuration/status-codes).
- **Exception of a muted callout** - `exception()` on the response returns the exception that `muteExceptions()` held back, for example to save its message on a record. See [Mute Exceptions](/advanced/mute-exceptions#exception).

**Breaking Changes**

- **Redirects** - A status code from `300` to `399` is now an error: `Callout.send()` throws it, and the logger gets it. To get the response back instead, add `successCode(302)`. See [Status Codes](/configuration/status-codes).
- **Empty path** - `PostOn('')` and the other HTTP methods no longer add a `/`. If the system needs it, write `PostOn('/')`.
- **Test mocks** - `Callout.mock()` now also matches the Named Credential, so two systems with the same path no longer share their responses. If a test mocks the same endpoint with `new HttpMock()` too, give it the complete URL there, such as `callout:FakeApi/posts/1`, because the longest match wins. See [Unit Tests](/mocking/unit-tests#several-responses).

## v0.3.0

**Features**

- **Query parameters for a whole system** - `query()` on the API adds a parameter to every request of its endpoints. See [Query Parameters](/configuration/query-parameters).
- **Client certificate for a whole system** - `clientCertificateName()` works on the API too. See [Client Certificate](/configuration/client-certificate).
- **Type per status code for a whole system** - `responseTypeForCode()` works on the API too. See [Response Types](/configuration/response-types#responsetypeforcode).

**Breaking Changes**

The interfaces and methods of an [endpoint](/callout/endpoint) moved from `Callout` to a new class, `Endpoint`. Facades and `Callout.send()` stay the same. Replace the old names in your code, from top to bottom:

| Before                                                              | After                                                                |
| ------------------------------------------------------------------- | -------------------------------------------------------------------- |
| `Callout.EndpointConfig`                                            | `Endpoint.Config`                                                    |
| `Callout.Endpoint`                                                  | `Endpoint.Definition`                                                |
| `Callout.Parameterized`                                             | `Endpoint.Parameterized`                                             |
| `Callout.Params`                                                    | `Endpoint.Params`                                                    |
| `Callout.OrgMockable`                                               | `Endpoint.OrgMockable`                                               |
| `Callout.OrgMock`                                                   | `Endpoint.OrgMock`                                                   |
| `Callout.GetOn()`, `PostOn()`, `PutOn()`, `PatchOn()`, `DeleteOn()` | `Endpoint.GetOn()`, `PostOn()`, `PutOn()`, `PatchOn()`, `DeleteOn()` |

- **Unlocked package** - Install [HTTP Mock Lib 1.4.0](/installation#install-via-unlocked-package) before the upgrade. The upgrade fails while classes in the org use the old names. Delete these classes, install the new version, and deploy them with the new names.
- **Test mocks** - `Callout.mock()` returns `Callout.Mock` instead of `HttpMock.HttpStubbing`. It has the same methods for the response, but no `whenGetOn()` and the like, and no `mock()`. To mock several paths in one chain, start with `new HttpMock()`. See [Unit Tests](/mocking/unit-tests#callout-mock).
- **Variables named `endpoint`** - Rename them in endpoint classes. They hide the class `Endpoint`, so `Endpoint.GetOn()` does not compile.

## v0.2.0 - 27-December-2026

**Breaking Changes**

- **Org mocks** - The name of an org mock moved into its first call: `Callout.OrgMock('Found')` instead of `Callout.OrgMock().name('Found')`.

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
