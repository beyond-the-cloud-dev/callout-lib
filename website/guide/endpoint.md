# Endpoint

An endpoint is one method and path of an external system, such as `GET /posts`, in a class of its own. The class describes the request and holds the types that only this endpoint uses:

```apex
public with sharing class FakeApiGetPosts implements Callout.Endpoint {
    public Callout.EndpointConfig config() {
        return Callout.GetOn('/posts')
            .timeout(20000)
            .successResponseType(FakeApiGetPosts.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public class Response {
        public List<Post> data;
    }

    public class Post {
        public Integer id;
        public String title;
    }
}
```

| Method     | What it does                                                                                           |
| ---------- | ------------------------------------------------------------------------------------------------------ |
| `config()` | Returns the [endpoint config](/guide/endpoint-config): method, path, headers, timeout, response types. |
| `api()`    | Returns the [facade](/guide/api) the endpoint belongs to.                                              |

## Optional Interfaces

| Interface               | Method                        | Purpose                                                                                            |
| ----------------------- | ----------------------------- | -------------------------------------------------------------------------------------------------- |
| `Callout.Parameterized` | `Params params(Object input)` | Maps the caller's input to the path, query, headers and body. See [Request Params](/guide/params). |
| `Callout.OrgMockable`   | `List<OrgMock> orgMocks()`    | Org mocks for scratch orgs. See [Org Mocks](/guide/org-mocks).                                     |

## Conventions

- **Name** the class after the system and the action: `FakeApiGetPost`, `SapCreateUser`.
- **Keep the types** inside the endpoint: `Request` for the input, `Response` for the response body.
- **One class per endpoint**, even when two endpoints share a path. `FakeApiGetPosts` and `FakeApiSearchPosts` both call `GET /posts`, with different query parameters and response types.
