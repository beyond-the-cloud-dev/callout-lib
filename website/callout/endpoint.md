# Endpoint

An endpoint is one HTTP method and path of an external system, such as `GET /posts`, in a class of its own. The class describes the request and holds the types that only this endpoint uses.

**Example**

```apex
public with sharing class FakeApiGetPosts implements Callout.Endpoint {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.EndpointConfig config() {
        return Callout.GetOn('/posts')
            .timeout(20000)
            .successResponseType(FakeApiGetPosts.Response.class);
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

## Callout.Endpoint

`api()` returns the [facade](/callout/api) the endpoint belongs to, and `config()` the settings of the endpoint.

**Signature**

```apex
public interface Endpoint {
    Api api();
    EndpointConfig config();
}
```

**Available Methods**

```apex
// Headers
EndpointConfig header(String name, String value);

// Timeout
EndpointConfig timeout(Integer timeout);

// Response Types
EndpointConfig successResponseType(System.Type type);
EndpointConfig errorResponseType(System.Type type);
EndpointConfig responseTypeForCode(Integer statusCode, System.Type type);

// Compression
EndpointConfig compressed();

// Client Certificate
EndpointConfig clientCertificateName(String certificateName);

// Logger
EndpointConfig logAll();
EndpointConfig logErrors();
EndpointConfig logNothing();

// Mute Exceptions
EndpointConfig muteExceptions();

// Stored, not used yet
EndpointConfig description(String description);
EndpointConfig requestType(System.Type type);
```

Every setting is optional. Except for `description()` and `requestType()`, each has its own page under Configuration or Advanced.

The endpoint and its facade name each other, so deploy them together.

## Method and Path

`config()` starts with the HTTP method and the path: [`GetOn`](/callout/get), [`PostOn`](/callout/post), [`PutOn`](/callout/put), [`PatchOn`](/callout/patch) or [`DeleteOn`](/callout/delete).

**Example**

```apex
Callout.GetOn('/posts/{postId}');
```

- The path is relative to the URL of the [Named Credential](/configuration/named-credential).
- Placeholders in braces take their values from the [request params](/callout/params#path).
- A fixed query string can stay in the path, such as `/posts?status=published`. Parameters from [`query()`](/callout/params#query) are added to it.

## Optional Interfaces

An endpoint can also implement:

- [`Callout.Parameterized`](/callout/params) - Maps the caller's input to the path, query, headers and body
- [`Callout.OrgMockable`](/mocking/org-mocks) - Declares the org mocks that answer in scratch orgs

## Conventions

- **Name** the class after the system and the action: `FakeApiGetPost`, `SapCreateUser`.
- **Keep the types** inside the endpoint: `Request` for the input, `Response` for the response body.
- **One class per endpoint**, even when two endpoints share a path. `FakeApiGetPosts` and `FakeApiSearchPosts` both call `GET /posts`, with different query parameters and response types.
