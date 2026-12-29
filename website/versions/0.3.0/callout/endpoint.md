# Endpoint

An endpoint is one HTTP method and path of an external system, such as `GET /posts`, in a class of its own. The class describes the request and holds the types that only this endpoint uses.

**Example**

```apex
public with sharing class FakeApiGetPosts implements Endpoint.Definition {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.GetOn('/posts')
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

## Endpoint.Definition

`api()` returns the [facade](/0.3.0/callout/api) the endpoint belongs to, and `config()` the settings of the endpoint.

**Signature**

```apex
public interface Definition {
    Callout.Api api();
    Config config();
}
```

**Available Methods**

```apex
// Headers
Config header(String name, String value);

// Timeout
Config timeout(Integer timeout);

// Response Types
Config successResponseType(System.Type type);
Config errorResponseType(System.Type type);
Config responseTypeForCode(Integer statusCode, System.Type type);

// Compression
Config compressed();

// Client Certificate
Config clientCertificateName(String certificateName);

// Logger
Config logAll();
Config logErrors();
Config logNothing();

// Mute Exceptions
Config muteExceptions();

// Stored, not used yet
Config description(String description);
Config requestType(System.Type type);
```

Every setting is optional. Except for `description()` and `requestType()`, each has its own page under Configuration or Advanced.

The endpoint and its facade name each other, so deploy them together.

## Method and Path

`config()` starts with the HTTP method and the path: [`GetOn`](/0.3.0/callout/get), [`PostOn`](/0.3.0/callout/post), [`PutOn`](/0.3.0/callout/put), [`PatchOn`](/0.3.0/callout/patch) or [`DeleteOn`](/0.3.0/callout/delete).

**Example**

```apex
Endpoint.GetOn('/posts/{postId}');
```

- The path is relative to the URL of the [Named Credential](/0.3.0/configuration/named-credential).
- Placeholders in braces take their values from the [request params](/0.3.0/callout/params#path).
- A fixed query string can stay in the path, such as `/posts?status=published`. Parameters from [`query()`](/0.3.0/callout/params#query) are added to it.

## Optional Interfaces

An endpoint can also implement:

- [`Endpoint.Parameterized`](/0.3.0/callout/params) - Maps the caller's input to the path, query, headers and body
- [`Endpoint.OrgMockable`](/0.3.0/mocking/org-mocks) - Declares the org mocks that answer in scratch orgs

Implement them on the endpoint, not on the [API](/0.3.0/callout/api). On an API they are ignored.

## Conventions

- **Name** the class after the system and the action: `FakeApiGetPost`, `SapCreateUser`.
- **Keep the types** inside the endpoint: `Request` for the input, `Response` for the response body.
- **One class per endpoint**, even when two endpoints share a path. `FakeApiGetPosts` and `FakeApiSearchPosts` both call `GET /posts`, with different query parameters and response types.
- **No variable named `endpoint`**. Apex ignores upper and lower case, so the variable hides the class `Endpoint`, and `Endpoint.GetOn()` does not compile.
