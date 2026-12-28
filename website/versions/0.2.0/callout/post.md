# Post

Create data with a `POST` request.

## PostOn

Start the config of a `POST` endpoint.

**Signature**

```apex
static Callout.EndpointConfig PostOn(String path);
```

### JSON Body

**Standard Apex**

```apex
HttpRequest request = new HttpRequest();
request.setMethod('POST');
request.setEndpoint('callout:FakeApi/posts');
request.setHeader('Content-Type', 'application/json');
request.setBody(JSON.serialize(post));

HttpResponse response = new Http().send(request);
CreatePostResponse createdPost = (CreatePostResponse) JSON.deserialize(
    response.getBody(),
    CreatePostResponse.class
);
```

**Callout Lib**

The input of `Callout.send()` is the body, serialized to JSON:

```apex
public with sharing class FakeApiCreatePost implements Callout.Endpoint {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.EndpointConfig config() {
        return Callout.PostOn('/posts')
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiCreatePost.Response.class);
    }

    public class Request {
        public String title;
        public String body;
        public String author;
    }

    public class Response {
        public Boolean success;
        public String message;
    }
}
```

```apex
// FakeApiCallout
public static FakeApiCreatePost.Response createPost(FakeApiCreatePost.Request request) {
    return (FakeApiCreatePost.Response) Callout.send(new FakeApiCreatePost(), request).body();
}
```

```apex
FakeApiCreatePost.Request request = new FakeApiCreatePost.Request();
request.title = 'Callout Lib';
request.body = 'One facade per system.';
request.author = 'Beyond The Cloud';

FakeApiCreatePost.Response response = FakeApiCallout.createPost(request);
```

### Form

**Standard Apex**

```apex
HttpRequest request = new HttpRequest();
request.setMethod('POST');
request.setEndpoint('callout:TokenApi/oauth/token');
request.setHeader('Content-Type', 'application/x-www-form-urlencoded');
request.setBody(
    'grant_type=client_credentials&scope=' +
    EncodingUtil.urlEncode(scope, 'UTF-8')
);

HttpResponse response = new Http().send(request);
```

**Callout Lib**

```apex
public Callout.EndpointConfig config() {
    return Callout.PostOn('/oauth/token')
        .header('Content-Type', 'application/x-www-form-urlencoded')
        .successResponseType(TokenApiGetToken.Response.class);
}

public Callout.Params params(Object scope) {
    return Callout.Params().bodyAsForm(new Map<String, Object>{
        'grant_type' => 'client_credentials',
        'scope' => scope
    });
}
```

### File

**Standard Apex**

```apex
HttpRequest request = new HttpRequest();
request.setMethod('POST');
request.setEndpoint('callout:FilesApi/invoices');
request.setHeader('Content-Type', 'application/pdf');
request.setBodyAsBlob(invoice);

HttpResponse response = new Http().send(request);
```

**Callout Lib**

```apex
public Callout.EndpointConfig config() {
    return Callout.PostOn('/invoices')
        .header('Content-Type', 'application/pdf');
}

public Callout.Params params(Object invoice) {
    return Callout.Params().bodyAsBlob((Blob) invoice);
}
```

Every kind of body is listed in [Request Params](/0.2.0/callout/params#body).
