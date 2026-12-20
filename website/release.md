---
outline: deep
---

# Changelog

## v0.1.0 (unreleased)

The first version is under development. The API can still change before it is released.

**Features**

- **Facades** — `Callout.Api`: one facade per external system. Its `config()` names the Named Credential the endpoints send through, and can set a timeout and headers for all of them. A facade that extends `Callout` works like a SOQL Lib selector: `FakeApiCallout.call().getPost(1)`. See [API](/guide/api).
- **One class per endpoint** — `Callout.Endpoint`: each endpoint describes its request in `config()` and names its facade in `api()`. See [Endpoint](/guide/endpoint).
- **Endpoint config** — `GET`, `POST`, `PUT`, `PATCH` and `DELETE`, with path placeholders, headers, timeout, gzip compression, client certificate and response types per endpoint. See [Endpoint Config](/guide/endpoint-config).
- **Request params** — `Callout.Parameterized` and `Callout.Params`: map the caller's input to path placeholders, query parameters, per-call headers and the body: JSON or text, form-urlencoded (`bodyAsForm()`), binary (`bodyAsBlob()`) or XML (`bodyDocument()`). Names and values are URL-encoded, a `Date` or `Datetime` is sent in ISO 8601 and a number in plain digits, a path placeholder without a value or with a blank, `.` or `..` value throws, and `null` query and header values are skipped. Header names are compared without regard to case. See [Request Params](/guide/params).
- **Typed responses** — `successResponseType()`, `errorResponseType()` and `responseTypeForCode()`: the body is deserialized into the type of its status code, and a status code of `400` or above throws `Callout.ErrorResponseException`. The API config can set the error response type for every endpoint of the system. `Map<String, Object>`, `List<Object>` and `Object` give the untyped body. See [Send & Response](/guide/send).
- **Response forms** — `Callout.send()` returns `Callout.Response`: the body deserialized into its response type with `body()`, as an untyped map with `bodyAsMap()`, as a `Blob` with `bodyAsBlob()`, or the raw `HttpResponse` with its status code and headers with `httpResponse()`. See [Send & Response](/guide/send#the-response).
- **Logging** — `Callout.Logger`: one class of your own receives the result of each logged callout, found in the org without registration. `logAll()`, `logErrors()` and `logNothing()` on the API config and the endpoint config set which callouts are logged; by default only errors. See [Logging](/guide/logging).
- **Mute exceptions** — `muteExceptions()` on the API config or the endpoint config: `Callout.send()` returns an empty `Callout.Response` instead of throwing `Callout.ErrorResponseException` or a `CalloutException`. See [Mute Exceptions](/guide/send#mute-exceptions).
- **Org mocks** — `Callout.OrgMockable` and `Callout.OrgMock`: mock scenarios next to the endpoint; the default one answers in scratch orgs, never in Apex tests. See [Org Mocks](/guide/org-mocks).
- **Test mocks** — `Callout.mock()`: mocks an endpoint in Apex tests by its class, through [HTTP Mock Lib](https://httpmock.beyondthecloud.dev). See [Unit Tests](/guide/org-mocks#unit-tests).

**Known Limitations**

- One `Callout.Logger` is used per org. With several, which one is used is not defined. See [Logging](/guide/logging#create-a-logger).
- Endpoints with the same HTTP method and path share one list of test mock responses. See [Unit Tests](/guide/org-mocks#unit-tests).
- The description of `Callout.ApiConfig`, and the description and request type of `Callout.EndpointConfig`, are stored but not used yet.
