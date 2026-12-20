# Introduction

Callout Lib is an Apex library for HTTP callouts in Salesforce. Each external system gets a facade class, and each endpoint of that system gets a small class of its own.

Callout Lib is part of [Apex Fluently](https://apexfluently.beyondthecloud.dev/), a suite of production-ready Salesforce libraries by [Beyond the Cloud](https://beyondthecloud.dev).

::: warning Work in progress
Callout Lib is under development and not ready for production use. The API is not final and can change before the first release. Follow the [GitHub repository](https://github.com/beyond-the-cloud-dev/callout-lib) for progress.
:::

## Why Callout Lib

- **See where callouts happen.** All callouts to one system go through its facade, such as `SapCallout` or `GoogleCallout`. `SapCallout.call().createUser(request)` tells a reader that the line calls SAP, without opening the implementation.
- **Small classes.** Each endpoint is its own class, such as `SapCreateUser` or `SapDeleteUser`. It holds the path, headers, timeout, its request and response types, and the mapping from the caller's input to the request.
- **Shared config in one place.** The facade's API config names the Named Credential, and every endpoint of the system sends through it.
- **Org mocks in scratch orgs.** Scratch orgs are usually not connected to external systems. An endpoint can declare org mocks, and the default one answers in scratch orgs instead of the real system.

## The Building Blocks

| Interface               | Role                                                                                  | Required | Example                     |
| ----------------------- | ------------------------------------------------------------------------------------- | -------- | --------------------------- |
| `Callout.Api`           | The facade of one external system. Fills in the API config its endpoints share.       | Yes      | `FakeApiCallout`            |
| `Callout.Endpoint`      | One endpoint: method, path, headers, timeout and response types.                      | Yes      | `FakeApiGetPost`            |
| `Callout.Parameterized` | Maps the caller's input to path placeholders, query parameters, headers and the body. | No       | `FakeApiGetPost.params()`   |
| `Callout.OrgMockable`   | Org mocks that answer in scratch orgs.                                                | No       | `FakeApiGetPost.orgMocks()` |

A call passes through all of them:

```apex
// 1. The caller asks the facade
FakeApiGetPost.Response post = FakeApiCallout.call().getPost(1);

// 2. The facade hands the endpoint and the input to Callout.send()
public FakeApiGetPost.Response getPost(Integer postId) {
    return (FakeApiGetPost.Response) send(new FakeApiGetPost(), postId).body();
}

// 3. The endpoint describes the request
public void config(Callout.EndpointConfig config) {
    config
        .getOn('/posts/{postId}')
        .header('Content-Type', 'application/json')
        .successResponseType(FakeApiGetPost.Response.class);
}

public void params(Callout.Params params, Object postId) {
    params.path('postId', postId);
}
```

## What `Callout.send()` Does

1. Calls `config()` of the facade and of the endpoint, which fill in the [API config](/guide/api#api-config) and the [endpoint config](/guide/endpoint-config).
2. Turns the input into [request params](/guide/params): through `params()` when the endpoint implements `Callout.Parameterized`, otherwise the input becomes the body.
3. Builds the request: `callout:<Named Credential><path>?<query>`, the HTTP method, the body, the headers, the timeout, compression and the client certificate.
4. Sends it, or lets the default [org mock](/guide/org-mocks) answer when the org is a scratch org.
5. Passes the result to the [logger](/guide/logging). By default only errors are logged: a status code of `400` and above, or an exception.
6. Returns a `Callout.Response`, which gives the body deserialized into the response type of its status code, as a map, as a `Blob`, or the raw `HttpResponse`. A status code of `400` or above throws `Callout.ErrorResponseException` instead, unless exceptions are [muted](/guide/send#mute-exceptions). See [Send & Response](/guide/send).

## Next Steps

- [Installation](/installation): deploy the `Callout` class and set up a Named Credential.
- [Getting Started](/getting-started): build a facade and a first endpoint.
- [Examples](/examples): 25 endpoints of a public test API, ready to deploy.

## License

Callout Lib is open-source and available under the MIT License.
