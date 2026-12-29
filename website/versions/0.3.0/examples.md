# Examples

Complete classes that combine several features.

## Reading a Post

The API holds what every endpoint of the system shares. The endpoint reads one post, and answers with an org mock in scratch orgs.

```apex
public with sharing class FakeApiCallout implements Callout.Api {
    public Callout.ApiConfig config() {
        return Callout.NamedCredential('FakeApi')
            .timeout(20000)
            .header('Accept', 'application/json')
            .errorResponseType(FakeApiCallout.Error.class);
    }

    public static FakeApiGetPost.Response getPost(Integer postId) {
        return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId).body();
    }

    public class Error {
        public String error;
        public String message;
    }
}
```

```apex
public with sharing class FakeApiGetPost implements Endpoint.Definition, Endpoint.Parameterized, Endpoint.OrgMockable {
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

    public List<Endpoint.OrgMock> orgMocks() {
        return new List<Endpoint.OrgMock>{
            Endpoint.OrgMock('Found')
                .body('{"id":1,"title":"Mocked post"}')
                .asDefault(),
            Endpoint.OrgMock('Not found')
                .statusCodeNotFound()
                .body('{"message":"Post not found."}')
        };
    }

    public class Response {
        public Integer id;
        public String title;
        public String author;
    }
}
```

The caller gets a typed post, or a typed error:

```apex
try {
    FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
    System.debug(post.title);
} catch (Callout.ErrorResponseException e) {
    FakeApiCallout.Error error = (FakeApiCallout.Error) e.error();
    System.debug(e.statusCode() + ': ' + error?.message);
}
```

The tests mock the endpoint by its class:

```apex
@IsTest
private class FakeApiCalloutTest {
    @IsTest
    static void shouldReturnPost() {
        Callout.mock(FakeApiGetPost.class).body('{"title":"Callout Lib"}');

        Test.startTest();
        FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
        Test.stopTest();

        Assert.areEqual('Callout Lib', post.title, 'Post should be mocked.');
    }

    @IsTest
    static void shouldThrowWhenPostDoesNotExist() {
        Callout.mock(FakeApiGetPost.class)
            .statusCodeNotFound()
            .body('{"message":"Post not found."}');

        try {
            FakeApiCallout.getPost(1);
            Assert.fail('A 404 should throw.');
        } catch (Callout.ErrorResponseException e) {
            FakeApiCallout.Error error = (FakeApiCallout.Error) e.error();
            Assert.areEqual('Post not found.', error.message, 'Error should be typed.');
        }
    }
}
```

See [Org Mocks](/0.3.0/mocking/org-mocks), [Response](/0.3.0/callout/response) and [Unit Tests](/0.3.0/mocking/unit-tests).

## Examples in the Repository

The repository has a full facade for a public test API, the [DevToolbox Fake API](https://www.devtoolbox.co.in/tools/fake-api-generator): 25 endpoints for posts, comments, users, products, todos and authentication. The code is in [`examples/main/deafault`](https://github.com/beyond-the-cloud-dev/callout-lib/tree/80e5a3670581857ddbe0e2d018f72c2550adad51/examples/main/deafault).

Deploy it to a scratch org or sandbox, and assign the permission set of its Named Credential:

```bash
sf project deploy start --source-dir force-app --source-dir examples --target-org <your-org>
sf org assign permset --name FakeApi --target-org <your-org>
```

```apex
FakeApiGetPosts.Response posts = FakeApiCallout.getPosts();
System.debug(posts.data[0].title);
```

The examples use `Callout` and `Endpoint` without a namespace, so they do not compile against the unlocked package.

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
