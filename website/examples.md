# Examples

The repository ships a full facade for a public test API, the [DevToolbox Fake API](https://www.devtoolbox.co.in/api/fake): 25 endpoints for posts, comments, users, products, todos and authentication. The code is in [`examples/main/deafault`](https://github.com/beyond-the-cloud-dev/callout-lib/tree/main/examples/main/deafault). See [Installation](/installation#try-the-examples) to deploy it.

## GET Without Input

The item has no adapter, and the facade sends it without input:

```apex
public with sharing class FakeApiGetPosts implements Callout.Item {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Get Posts')
            .timeout(20000)
            .getOn('/posts')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiGetPosts.Response.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public class Response {
        public List<Post> data;
    }

    public class Post {
        public Integer id;
        public String title;
        public String author;
    }
}
```

```apex
// FakeApiCallout
public static FakeApiGetPosts.Response getPosts() {
    return (FakeApiGetPosts.Response) Callout.send(new FakeApiGetPosts());
}
```

```apex
for (FakeApiGetPosts.Post post : FakeApiCallout.getPosts().data) {
    System.debug(post.title);
}
```

## GET with a Path Parameter

```apex
public Callout.EndpointConfig config() {
    return Callout.EndpointConfig
        .getOn('/posts/{postId}')
        .header('Content-Type', 'application/json')
        .responseType(FakeApiGetPost.Response.class);
}

public Callout.Params adapt(Object postId) {
    return Callout.params().path('postId', postId);
}
```

```apex
FakeApiGetPost.Response post = FakeApiCallout.getPost(1); // GET callout:FakeApi/posts/1
```

## GET with Query Parameters

The `Request` class collects the filters, and `adapt()` maps them to query parameters. `null` filters are skipped:

```apex
public with sharing class FakeApiSearchPosts implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .getOn('/posts')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiSearchPosts.Response.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object input) {
        Request request = (Request) input;
        return Callout.params()
            .query('search', request.keyword) // search and limit are reserved words in Apex
            .query('author', request.author)
            .query('page', request.page)
            .query('limit', request.pageSize);
    }

    public class Request {
        public String keyword;
        public String author;
        public Integer page;
        public Integer pageSize;
    }

    public class Response {
        public List<Post> data;
        public Meta meta;
    }

    // Post and Meta
}
```

```apex
FakeApiSearchPosts.Request request = new FakeApiSearchPosts.Request();
request.keyword = 'apex';
request.pageSize = 5;

FakeApiSearchPosts.Response response = FakeApiCallout.searchPosts(request);
// GET callout:FakeApi/posts?search=apex&limit=5
```

A single value works too. `FakeApiGetComments` takes the post Id as its input:

```apex
public Callout.Params adapt(Object postId) {
    return Callout.params().query('post_id', postId);
}
```

## POST with a Body

The `Request` class is the body. It is serialized with `JSON.serialize()`:

```apex
public with sharing class FakeApiCreatePost implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .postOn('/posts')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiCreatePost.Response.class)
            .requestType(FakeApiCreatePost.Request.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object request) {
        return Callout.params().body(request);
    }

    public class Request {
        public String title;
        public String body;
        public String author;
        public List<String> tags;
    }

    public class Response {
        public Boolean success;
        public String message;
        public Post data;
    }

    // Post
}
```

```apex
FakeApiCreatePost.Request request = new FakeApiCreatePost.Request();
request.title = 'Callout Lib';
request.body = 'One facade per system.';
request.author = 'Beyond The Cloud';

FakeApiCreatePost.Response response = FakeApiCallout.createPost(request);
```

This `adapt()` does what `Callout.send()` does without an adapter: the input becomes the body.

## PUT with a Path Parameter and a Body

One `Request` carries the Id for the path and the fields for the body. `transient` keeps the Id out of the JSON, and `JSON.serialize(request, true)` leaves out the fields the caller did not set:

```apex
public with sharing class FakeApiUpdateUser implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .putOn('/users/{userId}')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiUpdateUser.Response.class)
            .requestType(FakeApiUpdateUser.Request.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object input) {
        Request request = (Request) input;
        return Callout.params()
            .path('userId', request.userId)
            .body(JSON.serialize(request, true));
    }

    public class Request {
        public transient Integer userId;
        public String name;
        public String email;
        public String role;
    }

    // Response and User
}
```

```apex
FakeApiUpdateUser.Request request = new FakeApiUpdateUser.Request();
request.userId = 3;
request.role = 'admin';

FakeApiCallout.updateUser(request);
// PUT callout:FakeApi/users/3
// {"role":"admin"}
```

## DELETE with Org Mocks

```apex
public with sharing class FakeApiDeletePost implements Callout.Item, Callout.RequestAdapter, Callout.OrgMockable {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .deleteOn('/posts/{postId}')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiDeletePost.Response.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object postId) {
        return Callout.params().path('postId', postId);
    }

    public List<Callout.OrgMock> orgMocks() {
        return new List<Callout.OrgMock>{
            Callout.orgMock('Deleted').statusCodeOk().body('{"success":true,"message":"Mocked post deleted","id":1}').asDefault(),
            Callout.orgMock('Not found').statusCodeNotFound().body('{"success":false,"message":"Post not found."}')
        };
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
```

In a scratch org, `FakeApiCallout.deletePost(1)` returns the `Deleted` org mock. See [Org Mocks](/guide/org-mocks).

## All Endpoints

| Facade method     | Endpoint                       | Input      | Org mocks |
| ----------------- | ------------------------------ | ---------- | --------- |
| `getPosts()`      | `GET /posts`                   | none       |           |
| `getPost()`       | `GET /posts/{postId}`          | path       | Yes       |
| `searchPosts()`   | `GET /posts`                   | query      |           |
| `createPost()`    | `POST /posts`                  | body       | Yes       |
| `updatePost()`    | `PUT /posts/{postId}`          | path, body |           |
| `deletePost()`    | `DELETE /posts/{postId}`       | path       | Yes       |
| `getComments()`   | `GET /comments`                | query      |           |
| `createComment()` | `POST /comments`               | body       |           |
| `getUsers()`      | `GET /users`                   | query      |           |
| `getUser()`       | `GET /users/{userId}`          | path       |           |
| `createUser()`    | `POST /users`                  | body       |           |
| `updateUser()`    | `PUT /users/{userId}`          | path, body |           |
| `deleteUser()`    | `DELETE /users/{userId}`       | path       |           |
| `getProducts()`   | `GET /products`                | query      |           |
| `getProduct()`    | `GET /products/{productId}`    | path       |           |
| `createProduct()` | `POST /products`               | body       |           |
| `updateProduct()` | `PUT /products/{productId}`    | path, body |           |
| `deleteProduct()` | `DELETE /products/{productId}` | path       |           |
| `getTodos()`      | `GET /todos`                   | query      |           |
| `createTodo()`    | `POST /todos`                  | body       |           |
| `updateTodo()`    | `PUT /todos/{todoId}`          | path, body |           |
| `deleteTodo()`    | `DELETE /todos/{todoId}`       | path       |           |
| `login()`         | `POST /auth/login`             | body       |           |
| `register()`      | `POST /auth/register`          | body       |           |
| `getProfile()`    | `GET /auth/profile`            | none       |           |
