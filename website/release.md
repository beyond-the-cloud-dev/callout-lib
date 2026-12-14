---
outline: deep
---

# Changelog

## v0.1.0 (unreleased)

The first version is under development. The API can still change before it is released.

**Features**

- **Facades** — `Callout.Api` and `Callout.ApiConfig.namedCredential()`: one facade per external system names the Named Credential its endpoints send through. See [API](/guide/api).
- **One class per endpoint** — `Callout.Endpoint`: each endpoint describes its request in `config()` and names its facade in `api()`. See [Endpoint](/guide/endpoint).
- **Endpoint config** — `GET`, `POST`, `PUT`, `PATCH` and `DELETE`, with path placeholders, headers, timeout, gzip compression, client certificate and response type per endpoint. See [Endpoint Config](/guide/endpoint-config).
- **Request params** — `Callout.Parameterized` and `Callout.Params`: map the caller's input to path placeholders, query parameters, per-call headers and the body: JSON or text, binary (`bodyAsBlob()`) or XML (`bodyDocument()`). Values are URL-encoded, and `null` query and header values are skipped. See [Request Params](/guide/params).
- **Typed responses** — the response body is deserialized into the endpoint's response type. See [Send & Response](/guide/send).
- **Org mocks** — `Callout.OrgMockable` and `Callout.orgMock()`: mock scenarios next to the endpoint; the default one answers in scratch orgs, never in Apex tests. See [Org Mocks](/guide/org-mocks).

**Known Limitations**

- The status code is not checked, and only the deserialized body is returned. See [Send & Response](/guide/send#the-response).
- The timeout, headers and description of `Callout.ApiConfig`, and the description and request type of `Callout.EndpointConfig`, are stored but not used yet.
