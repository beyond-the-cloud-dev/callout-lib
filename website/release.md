---
outline: deep
---

# Changelog

## v1.0.0 (unreleased)

The first version is under development. The API can still change before it is released.

**Features**

- **Facades** — `Callout.Orchestrator` and `Callout.namedCredential()`: one facade per external system names the Named Credential its endpoints send through. See [Orchestrator](/guide/orchestrator).
- **One class per endpoint** — `Callout.Item`: each endpoint describes its request in `config()` and names its facade in `partOfOrchestrator()`. See [Callout Item](/guide/item).
- **Config** — `GET`, `POST`, `PUT`, `PATCH` and `DELETE`, with path placeholders, headers, timeout, gzip compression, client certificate and response type per endpoint. See [Config](/guide/config).
- **Request params** — `Callout.RequestAdapter` and `Callout.params()`: map the caller's input to path placeholders, query parameters and the body. Values are URL-encoded and `null` query values are skipped. See [Request Params](/guide/params).
- **Typed responses** — the response body is deserialized into the endpoint's response type. See [Send & Response](/guide/send).
- **Org mocks** — `Callout.OrgMockable` and `Callout.orgMock()`: mock scenarios next to the endpoint; the default one answers in scratch orgs, never in Apex tests. See [Org Mocks](/guide/org-mocks).

**Known Limitations**

- The status code is not checked, and only the deserialized body is returned. See [Send & Response](/guide/send#the-response).
- The timeout, headers and description of `Callout.Settings`, and the description and request type of `Callout.Config`, are stored but not used yet.
