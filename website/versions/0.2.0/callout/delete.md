# Delete

Delete data with a `DELETE` request.

## DeleteOn

Start the config of a `DELETE` endpoint.

**Signature**

```apex
static Callout.EndpointConfig DeleteOn(String path);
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
public with sharing class FakeApiDeletePost implements Callout.Endpoint, Callout.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.EndpointConfig config() {
        return Callout.DeleteOn('/posts/{postId}');
    }

    public Callout.Params params(Object postId) {
        return Callout.Params().path('postId', postId);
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

This endpoint has no response type, so the facade method returns nothing. A status code of `400` or above still throws [`Callout.ErrorResponseException`](/0.2.0/callout/response#callout-errorresponseexception).

When you need the body of the response, add a [response type](/0.2.0/configuration/response-types), as in [Get](/0.2.0/callout/get#path-parameter).
