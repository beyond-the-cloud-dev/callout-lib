# Endpoint

An endpoint is one method and path of an external system, such as `GET /posts/{postId}`, in a class of its own: `FakeApiGetPost`, `FakeApiCreatePost`, `SapCreateUser`. The class describes the request and holds the types that only this endpoint uses.

```apex
public interface Endpoint {
    void config(EndpointConfig config);
    Api api();
}
```

| Method     | What it does                                                                                                                       |
| ---------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| `config()` | Fills in the [endpoint config](/guide/endpoint-config) that Callout Lib passes in: method, path, headers, timeout, response types. |
| `api()`    | Returns the [facade](/guide/api) the endpoint belongs to. Its API config names the Named Credential.                               |

## Example

```apex
public with sharing class FakeApiGetPosts implements Callout.Endpoint {
    public void config(Callout.EndpointConfig config) {
        config
            .description('Fake API Get Posts')
            .timeout(20000)
            .getOn('/posts')
            .header('Content-Type', 'application/json')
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
        public String body;
        public String author;
        public List<String> tags;
        public Integer likes;
        public Datetime created_at;
    }
}
```

`Callout.send()` calls `config()` and `api().config()` on every send.

## Optional Interfaces

An endpoint can implement two more interfaces:

| Interface               | Method                                     | Purpose                                                                               |
| ----------------------- | ------------------------------------------ | ------------------------------------------------------------------------------------- |
| `Callout.Parameterized` | `void params(Params params, Object input)` | Maps the caller's input to path, query and body. See [Request Params](/guide/params). |
| `Callout.OrgMockable`   | `List<OrgMock> orgMocks()`                 | Org mocks for scratch orgs. See [Org Mocks](/guide/org-mocks).                        |

```apex
public with sharing class FakeApiGetPost implements Callout.Endpoint, Callout.Parameterized, Callout.OrgMockable {
    // ...
}
```

## Conventions

- **Name** the class after the system and the action: `FakeApiGetPost`, `SapCreateUser`.
- **Keep the types** of the endpoint inside it: `Request` for the input, `Response` for the response body, and any nested types such as `Post` or `Meta`.
- **One class per endpoint**, even when two endpoints share a path. `FakeApiGetPosts` and `FakeApiSearchPosts` both call `GET /posts`, with different query parameters and response types.
