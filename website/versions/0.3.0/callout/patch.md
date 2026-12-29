# Patch

Change some fields of existing data with a `PATCH` request.

## PatchOn

Start the config of a `PATCH` endpoint.

**Signature**

```apex
static Endpoint.Config PatchOn(String path);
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

`JSON.serialize(request, true)` leaves out the fields that are `null`:

```apex
public with sharing class FakeApiPatchPost implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.PatchOn('/posts/{postId}')
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiPatchPost.Response.class);
    }

    public Endpoint.Params params(Object input) {
        Request request = (Request) input;
        return Endpoint.Params()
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
