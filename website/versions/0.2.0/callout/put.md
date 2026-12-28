# Put

Update data with a `PUT` request.

## PutOn

Start the config of a `PUT` endpoint.

**Signature**

```apex
static Callout.EndpointConfig PutOn(String path);
```

### Path Parameter and Body

**Standard Apex**

```apex
HttpRequest request = new HttpRequest();
request.setMethod('PUT');
request.setEndpoint('callout:FakeApi/posts/' + postId);
request.setHeader('Content-Type', 'application/json');
request.setBody(JSON.serialize(post));

HttpResponse response = new Http().send(request);
UpdatePostResponse updatedPost = (UpdatePostResponse) JSON.deserialize(
    response.getBody(),
    UpdatePostResponse.class
);
```

**Callout Lib**

One `Request` carries the Id for the path and the fields for the body. `transient` keeps the Id out of the JSON:

```apex
public with sharing class FakeApiUpdatePost implements Callout.Endpoint, Callout.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.EndpointConfig config() {
        return Callout.PutOn('/posts/{postId}')
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiUpdatePost.Response.class);
    }

    public Callout.Params params(Object input) {
        Request request = (Request) input;
        return Callout.Params()
            .path('postId', request.postId)
            .body(request);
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
public static FakeApiUpdatePost.Response updatePost(FakeApiUpdatePost.Request request) {
    return (FakeApiUpdatePost.Response) Callout.send(new FakeApiUpdatePost(), request).body();
}
```

```apex
FakeApiUpdatePost.Request request = new FakeApiUpdatePost.Request();
request.postId = 1;
request.title = 'Callout Lib';
request.body = 'One facade per system.';

FakeApiUpdatePost.Response response = FakeApiCallout.updatePost(request);
// PUT callout:FakeApi/posts/1
// {"title":"Callout Lib","body":"One facade per system."}
```

The body also contains the fields that the caller did not set, as `null`. To leave them out, see [Patch](/0.2.0/callout/patch).
