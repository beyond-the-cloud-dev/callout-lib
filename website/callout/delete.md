# Delete

Delete data with a `DELETE` request.

## DeleteOn

Start the config of a `DELETE` endpoint.

**Signature**

```apex
static Endpoint.Config DeleteOn(String path);
```

### Path Parameter

**Standard Apex**

```apex
HttpRequest request = new HttpRequest();
request.setMethod('DELETE');
request.setEndpoint('callout:FakeApi/posts/' + postId);

HttpResponse response = new Http().send(request);
```

**Callout Lib**

```apex
public with sharing class FakeApiDeletePost implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.DeleteOn('/posts/{postId}');
    }

    public Endpoint.Params params(Object postId) {
        return Endpoint.Params().path('postId', postId);
    }
}
```

```apex
// FakeApiCallout
public static void deletePost(Integer postId) {
    Callout.send(new FakeApiDeletePost(), postId);
}
```

```apex
FakeApiCallout.deletePost(1);
// DELETE callout:FakeApi/posts/1
```

This endpoint has no response type, so the facade method returns nothing. An [error status code](/configuration/status-codes) still throws [`Callout.ErrorResponseException`](/callout/response#callout-errorresponseexception).

When you need the body of the response, add a [response type](/configuration/response-types), as in [Get](/callout/get#path-parameter).
