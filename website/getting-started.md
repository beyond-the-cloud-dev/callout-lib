# Getting Started

Before you start, [install Callout Lib](/installation) and create a [Named Credential](/configuration/named-credential#setup) for the external system.

## 1. Create the API

Create one class per external system. It implements [`Callout.Api`](/callout/api) and holds the settings that all endpoints share.

```apex
public with sharing class FakeApiCallout implements Callout.Api {
    public Callout.ApiConfig config() {
        return Callout.NamedCredential('FakeApi')
            .timeout(20000)
            .header('Accept', 'application/json');
    }
}
```

## 2. Create an Endpoint

Create one class per endpoint (path). It implements [`Endpoint.Definition`](/callout/endpoint) and holds the method, the path and the response type.

```apex
public with sharing class FakeApiGetPost implements Endpoint.Definition {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.GetOn('/posts/{postId}')
            .successResponseType(FakeApiGetPost.Response.class);
    }

    public class Response {
        public Integer id;
        public String title;
    }
}
```

## 3. Add Optional Interfaces

| Interface                                    | Use it to                                                    |
| -------------------------------------------- | ------------------------------------------------------------ |
| [`Endpoint.Parameterized`](/callout/params)  | Put the caller's input into the path, query, headers or body |
| [`Endpoint.OrgMockable`](/mocking/org-mocks) | Answer callouts in scratch orgs and sandboxes                |

The path has a `{postId}` placeholder, so this endpoint needs `Endpoint.Parameterized`:

```apex
public with sharing class FakeApiGetPost implements Endpoint.Definition, Endpoint.Parameterized {
    // api(), config() and Response

    public Endpoint.Params params(Object postId) {
        return Endpoint.Params().path('postId', postId);
    }
}
```

## 4. Add a Method to the API (Optional)

```apex
public with sharing class FakeApiCallout implements Callout.Api {
    // config()

    public static FakeApiGetPost.Response getPost(Integer postId) {
        return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId).body();
    }
}
```

For other options, see [Ways to Send a Request](/callout/api#ways-to-send-a-request).

## 5. Make the Callout

```apex
FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
// GET callout:FakeApi/posts/1
```
