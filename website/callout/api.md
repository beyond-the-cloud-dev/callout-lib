# API

The API is the facade of one external system. It holds the settings that all its endpoints share, such as the Named Credential, default timeout, headers and logging.

**Example**

```apex
public with sharing class FakeApiCallout implements Callout.Api {
    public Callout.ApiConfig config() {
        return Callout.NamedCredential('FakeApi')
            .timeout(20000)
            .header('Accept', 'application/json')
            .query('format', 'json')
            .successCode(304)
            .logAll();
    }
}
```

## Callout.Api

**Signature**

```apex
public interface Api {
    ApiConfig config();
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
// Stored
ApiConfig description(String text);
```

An [endpoint](/callout/endpoint) can replace most of these settings. See [Which Setting Wins](/architecture/execution#which-setting-wins).

## Callout.send

**Signature**

```apex
static Callout.Response send(Endpoint.Definition endpoint);
static Callout.Response send(Endpoint.Definition endpoint, Object input);
```

## Ways to Send a Request

All three send the same request.

### 1. Facade (Recommended)

```apex
public with sharing class FakeApiCallout implements Callout.Api {
    public Callout.ApiConfig config() {
        return Callout.NamedCredential('FakeApi');
    }

    public static FakeApiGetPost.Response getPost(Integer postId) {
        return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId).body();
    }
}
```

```apex
FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
```

Input and response are typed, and a search for `FakeApiCallout.` finds every callout to the system.

### 2. Send Method in the Endpoint

```apex
public with sharing class FakeApiGetPost implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.GetOn('/posts/{postId}')
            .successResponseType(FakeApiGetPost.Response.class);
    }

    public Endpoint.Params params(Object postId) {
        return Endpoint.Params().path('postId', postId);
    }

    public static Response send(Integer postId) {
        return (Response) Callout.send(new FakeApiGetPost(), postId).body();
    }

    public class Response {
        public Integer id;
        public String title;
    }
}
```

```apex
FakeApiGetPost.Response post = FakeApiGetPost.send(1);
```

Input and response are typed, and everything about the endpoint is in one class. The facade keeps only `config()`, so the callouts of the system are not listed in one place.

### 3. Callout.send Directly

```apex
FakeApiGetPost.Response post = (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), 1).body();
```

Every caller casts the response, and the compiler does not check the input. Use it for a single call, or when you need the whole [response](/callout/response), such as its headers.
