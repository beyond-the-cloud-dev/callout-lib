# API

The API is the facade of one external system, such as `SapCallout` or `FakeApiCallout`. It holds the settings that all endpoints of the system share, and one method per endpoint.

**Example**

```apex
public with sharing class FakeApiCallout implements Callout.Api {
    public Callout.ApiConfig config() {
        return Callout.NamedCredential('FakeApi');
    }

    public static FakeApiGetPosts.Response getPosts() {
        return (FakeApiGetPosts.Response) Callout.send(new FakeApiGetPosts()).body();
    }

    public static FakeApiGetPost.Response getPost(Integer postId) {
        return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId).body();
    }
}
```

```apex
FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
```

## Callout.Api

Implement it on the facade class. `config()` returns the settings of the system.

**Signature**

```apex
public interface Api {
    ApiConfig config();
}
```

**Example**

```apex
public Callout.ApiConfig config() {
    return Callout.NamedCredential('FakeApi')
        .timeout(20000)
        .header('Accept', 'application/json')
        .errorResponseType(FakeApiCallout.Error.class);
}
```

**Available Methods**

```apex
// Named Credential, already set by Callout.NamedCredential()
ApiConfig namedCredential(String name);

// Headers
ApiConfig header(String name, String value);

// Query Parameters
ApiConfig query(String name, Object value);

// Timeout
ApiConfig timeout(Integer timeout);

// Status Codes
ApiConfig successCode(Integer statusCode);
ApiConfig successCodes(Set<Integer> statusCodes);
ApiConfig errorCode(Integer statusCode);
ApiConfig errorCodes(Set<Integer> statusCodes);

// Response Types
ApiConfig errorResponseType(System.Type type);
ApiConfig responseTypeForCode(Integer statusCode, System.Type type);

// Client Certificate
ApiConfig clientCertificateName(String certificateName);

// Logger
ApiConfig logAll();
ApiConfig logErrors();
ApiConfig logNothing();

// Mute Exceptions
ApiConfig muteExceptions();

// Stored, not used yet
ApiConfig description(String text);
```

Except for `description()`, every setting has its own page under Configuration or Advanced. An [endpoint](/callout/endpoint) can replace most of them for its own requests, see [Which Setting Wins](/architecture/execution#which-setting-wins).

## Callout.send

Send an endpoint and get its [response](/callout/response).

**Signature**

```apex
static Callout.Response send(Endpoint.Definition endpoint);
static Callout.Response send(Endpoint.Definition endpoint, Object input);
```

**Example**

```apex
public static FakeApiCreatePost.Response createPost(FakeApiCreatePost.Request request) {
    return (FakeApiCreatePost.Response) Callout.send(new FakeApiCreatePost(), request).body();
}
```

The input becomes the [request params](/callout/params) of the endpoint. `body()` returns an `Object`, so the facade method casts it once and callers get a typed response.

## Ways to Send a Request

There are three ways to send the same request. All of them end in `Callout.send()`, so settings, errors, logging and [mocks](/mocking/unit-tests) work the same.

### 1. Facade (Recommended)

The facade has one method per endpoint.

```apex
// in FakeApiCallout
public static FakeApiGetPost.Response getPost(Integer postId) {
    return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId).body();
}
```

```apex
FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
```

The input and the response are typed, and a search for `FakeApiCallout.` finds every callout to the system.

### 2. Send Method in the Endpoint

The endpoint has its own static `send` method, and the facade keeps only `config()`.

```apex
// in FakeApiGetPost
public static Response send(Integer postId) {
    return (Response) Callout.send(new FakeApiGetPost(), postId).body();
}
```

```apex
FakeApiGetPost.Response post = FakeApiGetPost.send(1);
```

The input and the response are typed here too, and everything about the endpoint is in one class. The methods of the system are not listed in one place.

### 3. Callout.send Directly

No extra method is needed.

```apex
FakeApiGetPost.Response post = (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), 1).body();
```

Every caller casts the response, and the compiler does not check the type of the input. Use it for a single call, or when you need the whole [response](/callout/response), such as its headers.

## Facade in a Core Package

A facade method names its endpoint class, so a facade in a core package cannot have methods for endpoints in team packages. Keep only `config()` in the core class, and let each team add the methods to a class in its own package.
