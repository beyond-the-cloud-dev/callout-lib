---
outline: deep
---

# Changelog

## v0.1.0 (unreleased)

The first version is under development. The API can still change before it is released.

**Features**

- **Facades** — `Callout.Api` and `Callout.ApiConfig.namedCredential()`: one facade per external system names the Named Credential its endpoints send through. See [API](/guide/api).
- **One class per endpoint** — `Callout.Endpoint`: each endpoint describes its request in `config()` and names its facade in `api()`. See [Endpoint](/guide/endpoint).
- **Endpoint config** — `GET`, `POST`, `PUT`, `PATCH` and `DELETE`, with path placeholders, headers, timeout, gzip compression, client certificate and response types per endpoint. See [Endpoint Config](/guide/endpoint-config).
- **Request params** — `Callout.Parameterized` and `Callout.Params`: map the caller's input to path placeholders, query parameters, per-call headers and the body: JSON or text, binary (`bodyAsBlob()`) or XML (`bodyDocument()`). Values are URL-encoded, and `null` query and header values are skipped. See [Request Params](/guide/params).
- **Typed responses** — `successResponseType()`, `errorResponseType()` and `responseTypeForCode()`: the body is deserialized into the type of its status code, and a status code of `400` or above throws `Callout.ErrorResponseException`. The API config can set the error response type for every endpoint of the system. See [Send & Response](/guide/send).
- **Org mocks** — `Callout.OrgMockable` and `Callout.orgMock()`: mock scenarios next to the endpoint; the default one answers in scratch orgs, never in Apex tests. See [Org Mocks](/guide/org-mocks).
- **Test mocks** — `Callout.mock()`: mocks an endpoint in Apex tests by its class, through [HTTP Mock Lib](https://httpmock.beyondthecloud.dev). See [Unit Tests](/guide/org-mocks#unit-tests).

**Known Limitations**

- Only the deserialized body of a successful response is returned, without its status code and headers. See [Send & Response](/guide/send#the-response).
- Endpoints with the same HTTP method and path share one list of test mock responses. See [Unit Tests](/guide/org-mocks#unit-tests).
- The timeout, headers and description of `Callout.ApiConfig`, and the description and request type of `Callout.EndpointConfig`, are stored but not used yet.
