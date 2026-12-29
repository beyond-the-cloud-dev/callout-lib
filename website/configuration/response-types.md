# Response Types

Choose the Apex class that a response body is deserialized into.

**Example**

```apex
public Endpoint.Config config() {
    return Endpoint.PostOn('/posts')
        .successResponseType(FakeApiCreatePost.Response.class)
        .errorResponseType(FakeApiCreatePost.Error.class)
        .responseTypeForCode(409, FakeApiCreatePost.Conflict.class);
}
```

- Every type is optional. Without one, the body comes back as `null`.
- For a body without a fixed shape, use `Map<String, Object>.class`, `List<Object>.class` or `Object.class`.

## successResponseType

The type for the status codes from `200` to `299`. The body comes from [`body()`](/callout/response#callout-response).

**Signature**

```apex
Endpoint.Config successResponseType(System.Type type);
```

**Standard Apex**

```apex
PostResponse post = (PostResponse) JSON.deserialize(
    response.getBody(),
    PostResponse.class
);
```

**Callout Lib**

```apex
Endpoint.GetOn('/posts/{postId}')
    .successResponseType(FakeApiGetPost.Response.class);
```

## errorResponseType

The type for the status codes from `300` to `599`. The body comes from [`error()`](/callout/response#callout-errorresponseexception).

**Signature**

```apex
Callout.ApiConfig errorResponseType(System.Type type); // All endpoints
Endpoint.Config errorResponseType(System.Type type);   // One endpoint
```

**Example**

A system usually returns its errors in one format. Declare it once, in the API. An endpoint with its own error type wins over it.

```apex
public with sharing class FakeApiCallout implements Callout.Api {
    public Callout.ApiConfig config() {
        return Callout.NamedCredential('FakeApi')
            .errorResponseType(FakeApiCallout.Error.class);
    }

    public class Error {
        public String error;
        public String message;
    }
}
```

## responseTypeForCode

The type for one status code. It replaces the success or error response type.

**Signature**

```apex
Callout.ApiConfig responseTypeForCode(Integer statusCode, System.Type type); // All endpoints
Endpoint.Config responseTypeForCode(Integer statusCode, System.Type type);   // One endpoint
```

**Example**

```apex
// API
Callout.NamedCredential('FakeApi')
    .responseTypeForCode(429, FakeApiCallout.RateLimit.class);

// Endpoint
Endpoint.PostOn('/posts')
    .responseTypeForCode(409, FakeApiCreatePost.Conflict.class);
```

- For the same status code, the endpoint wins over the API.
- A type set on the API also replaces the success and error response types of the endpoint.
- When a success status code has a type of its own, check the status code before you cast `body()`.
