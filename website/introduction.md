# Introduction

Callout Lib is an Apex library for HTTP callouts in Salesforce. Each external system gets a facade class, and each endpoint of that system gets a small class of its own.

Callout Lib is part of [Apex Fluently](https://apexfluently.beyondthecloud.dev/), a suite of production-ready Salesforce libraries by [Beyond the Cloud](https://beyondthecloud.dev).

::: warning Beta
Callout Lib is in beta, and its API can still change. Follow the [GitHub repository](https://github.com/beyond-the-cloud-dev/callout-lib) for updates.
:::

## Why Callout Lib

- **See where callouts happen.** All callouts to one system go through its facade. `SapCallout.createUser(request)` tells a reader that the line calls SAP.
- **Small classes.** Each endpoint is its own class, such as `SapCreateUser`. It holds the path, headers, timeout, and the request and response types.
- **Shared config in one place.** The facade names the Named Credential once, for every endpoint of the system.
- **Mocks in scratch orgs.** Scratch orgs are usually not connected to external systems. An endpoint can declare org mocks that answer instead.

## The Building Blocks

| Interface               | Role                                                                     | Required | Example                     |
| ----------------------- | ------------------------------------------------------------------------ | -------- | --------------------------- |
| `Callout.Api`           | The facade of one external system, with the config its endpoints share.  | Yes      | `FakeApiCallout`            |
| `Callout.Endpoint`      | One endpoint: method, path, headers, timeout and response types.         | Yes      | `FakeApiGetPost`            |
| `Callout.Parameterized` | Maps the caller's input to the path, query, headers and body.            | No       | `FakeApiGetPost.params()`   |
| `Callout.OrgMockable`   | Org mocks that answer in scratch orgs.                                   | No       | `FakeApiGetPost.orgMocks()` |
| `Callout.Logger`        | Receives the result of failed callouts, or of all callouts. One per org. | No       | `CalloutDebugLogger`        |

This is how they work together:

```apex
// 1. The caller asks the facade
FakeApiGetPost.Response post = FakeApiCallout.getPost(1);

// 2. The facade hands the endpoint and the input to Callout.send()
public static FakeApiGetPost.Response getPost(Integer postId) {
    return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId).body();
}

// 3. The endpoint describes the request
public Callout.EndpointConfig config() {
    return Callout.GetOn('/posts/{postId}').successResponseType(FakeApiGetPost.Response.class);
}

public Callout.Params params(Object postId) {
    return Callout.Params().path('postId', postId);
}
```

## What `Callout.send()` Does

1. Reads the [API config](/guide/api#api-config) of the facade and the [endpoint config](/guide/endpoint-config).
2. Turns the input into [request params](/guide/params).
3. Builds the request to `callout:<Named Credential><path>?<query>`.
4. Sends it. In a scratch org, the default [org mock](/guide/org-mocks) answers instead.
5. Passes errors to your [logger](/guide/logging), when the org has one.
6. Returns a [`Callout.Response`](/guide/send#the-response), or throws [`Callout.ErrorResponseException`](/guide/send#error-responses) for a status code of `400` or above.

## Next Steps

- [Installation](/installation): install Callout Lib and set up a Named Credential.
- [Getting Started](/getting-started): build a facade and a first endpoint.
- [Examples](/examples): 25 endpoints of a public test API, ready to deploy.

## License

Callout Lib is open-source and available under the MIT License.
