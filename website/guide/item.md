# Callout Item

A callout item is one endpoint of an external system, in a class of its own: `FakeApiGetPost`, `FakeApiCreatePost`, `SapCreateUser`. The class describes the request and holds the types that only this endpoint uses.

```apex
public interface Item {
    EndpointConfig config();
    Orchestrator partOfOrchestrator();
}
```

| Method                 | Returns                                                                                               |
| ---------------------- | ----------------------------------------------------------------------------------------------------- |
| `config()`             | The [endpoint config](/guide/endpoint-config): method, path, headers, timeout, response type.         |
| `partOfOrchestrator()` | The [facade](/guide/orchestrator) the endpoint belongs to. Its API config names the Named Credential. |

## Example

```apex
public with sharing class FakeApiGetPosts implements Callout.Item {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Get Posts')
            .timeout(20000)
            .getOn('/posts')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiGetPosts.Response.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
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

`Callout.send()` calls `config()` and `partOfOrchestrator().config()` on every send.

## Optional Interfaces

An item can implement two more interfaces:

| Interface                | Method                       | Purpose                                                                               |
| ------------------------ | ---------------------------- | ------------------------------------------------------------------------------------- |
| `Callout.RequestAdapter` | `Params adapt(Object input)` | Maps the caller's input to path, query and body. See [Request Params](/guide/params). |
| `Callout.OrgMockable`    | `List<OrgMock> orgMocks()`   | Org mocks for scratch orgs. See [Org Mocks](/guide/org-mocks).                        |

```apex
public with sharing class FakeApiGetPost implements Callout.Item, Callout.RequestAdapter, Callout.OrgMockable {
    // ...
}
```

## Conventions

- **Name** the class after the system and the action: `FakeApiGetPost`, `SapCreateUser`.
- **Keep the types** of the endpoint inside it: `Request` for the input, `Response` for the response body, and any nested types such as `Post` or `Meta`.
- **One class per endpoint**, even when two endpoints share a path. `FakeApiGetPosts` and `FakeApiSearchPosts` both call `GET /posts`, with different query parameters and response types.
