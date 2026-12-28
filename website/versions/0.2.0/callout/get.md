# Get

Read data with a `GET` request.

## GetOn

Start the config of a `GET` endpoint.

**Signature**

```apex
static Callout.EndpointConfig GetOn(String path);
```

### Without Input

**Standard Apex**

```apex
HttpRequest request = new HttpRequest();
request.setMethod('GET');
request.setEndpoint('callout:FakeApi/posts');

HttpResponse response = new Http().send(request);
PostsResponse posts = (PostsResponse) JSON.deserialize(
    response.getBody(),
    PostsResponse.class
);
```

**Callout Lib**

```apex
public with sharing class FakeApiGetPosts implements Callout.Endpoint {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.EndpointConfig config() {
        return Callout.GetOn('/posts')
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

```apex
// FakeApiCallout
public static FakeApiGetPosts.Response getPosts() {
    return (FakeApiGetPosts.Response) Callout.send(new FakeApiGetPosts()).body();
}
```

```apex
FakeApiGetPosts.Response posts = FakeApiCallout.getPosts();
```

### Path Parameter

**Standard Apex**

```apex
HttpRequest request = new HttpRequest();
request.setMethod('GET');
request.setEndpoint('callout:FakeApi/posts/' + postId);

HttpResponse response = new Http().send(request);
PostResponse post = (PostResponse) JSON.deserialize(
    response.getBody(),
    PostResponse.class
);
```

**Callout Lib**

```apex
public with sharing class FakeApiGetPost implements Callout.Endpoint, Callout.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.EndpointConfig config() {
        return Callout.GetOn('/posts/{postId}')
            .successResponseType(FakeApiGetPost.Response.class);
    }

    public Callout.Params params(Object postId) {
        return Callout.Params().path('postId', postId);
    }

    public class Response {
        public Integer id;
        public String title;
    }
}
```

```apex
// FakeApiCallout
public static FakeApiGetPost.Response getPost(Integer postId) {
    return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId).body();
}
```

```apex
FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
// GET callout:FakeApi/posts/1
```

### Query Parameters

**Standard Apex**

```apex
List<String> parameters = new List<String>();

if (keyword != null) {
    parameters.add('search=' + EncodingUtil.urlEncode(keyword, 'UTF-8'));
}
if (author != null) {
    parameters.add('author=' + EncodingUtil.urlEncode(author, 'UTF-8'));
}

HttpRequest request = new HttpRequest();
request.setMethod('GET');
request.setEndpoint('callout:FakeApi/posts?' + String.join(parameters, '&'));

HttpResponse response = new Http().send(request);
PostsResponse posts = (PostsResponse) JSON.deserialize(
    response.getBody(),
    PostsResponse.class
);
```

**Callout Lib**

A `null` value is skipped, so optional filters need no `if`:

```apex
public with sharing class FakeApiSearchPosts implements Callout.Endpoint, Callout.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.EndpointConfig config() {
        return Callout.GetOn('/posts')
            .successResponseType(FakeApiSearchPosts.Response.class);
    }

    public Callout.Params params(Object input) {
        Request request = (Request) input;
        return Callout.Params()
            .query('search', request.keyword)
            .query('author', request.author);
    }

    public class Request {
        public String keyword;
        public String author;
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

```apex
// FakeApiCallout
public static FakeApiSearchPosts.Response searchPosts(FakeApiSearchPosts.Request request) {
    return (FakeApiSearchPosts.Response) Callout.send(new FakeApiSearchPosts(), request).body();
}
```

```apex
FakeApiSearchPosts.Request request = new FakeApiSearchPosts.Request();
request.keyword = 'apex';

FakeApiSearchPosts.Response posts = FakeApiCallout.searchPosts(request);
// GET callout:FakeApi/posts?search=apex
```
