# Patch

Change some fields of existing data with a `PATCH` request.

## PatchOn

Start the config of a `PATCH` endpoint.

**Signature**

```apex
static Callout.EndpointConfig PatchOn(String path);
```

### Changed Fields Only

**Standard Apex**

```apex
HttpRequest request = new HttpRequest();
request.setMethod('PATCH');
request.setEndpoint('callout:FakeApi/posts/' + postId);
request.setHeader('Content-Type', 'application/json');
request.setBody(JSON.serialize(post, true));

HttpResponse response = new Http().send(request);
```

**Callout Lib**

`JSON.serialize(request, true)` leaves out the fields that the caller did not set:

```apex
public with sharing class FakeApiPatchPost implements Callout.Endpoint, Callout.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.EndpointConfig config() {
        return Callout.PatchOn('/posts/{postId}')
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiPatchPost.Response.class);
    }

    public Callout.Params params(Object input) {
        Request request = (Request) input;
        return Callout.Params()
            .path('postId', request.postId)
            .body(JSON.serialize(request, true));
    }

    public class Request {
        public transient Integer postId;
        public String title;
        public String body;
    }

    public class Response {
        public Boolean success;
        public String message;
    }
}
```

```apex
// FakeApiCallout
public static FakeApiPatchPost.Response patchPost(FakeApiPatchPost.Request request) {
    return (FakeApiPatchPost.Response) Callout.send(new FakeApiPatchPost(), request).body();
}
```

```apex
FakeApiPatchPost.Request request = new FakeApiPatchPost.Request();
request.postId = 1;
request.title = 'Callout Lib';

FakeApiPatchPost.Response response = FakeApiCallout.patchPost(request);
// PATCH callout:FakeApi/posts/1
// {"title":"Callout Lib"}
```
