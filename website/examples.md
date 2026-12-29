# Examples

::: info
Check more examples in the [repository](https://github.com/beyond-the-cloud-dev/callout-lib/tree/main/examples/main/deafault/classes).
:::

## Reading a Post

**API**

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

**Endpoint**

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

**Usage**

```apex
try {
    FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
    System.debug(post.title);
} catch (Callout.ErrorResponseException e) {
    FakeApiCallout.Error error = (FakeApiCallout.Error) e.error();
    System.debug(e.statusCode() + ': ' + error?.message);
}
```

**Tests**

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

## Examples in the Repository

The [`examples`](https://github.com/beyond-the-cloud-dev/callout-lib/tree/main/examples/main/deafault) folder has 25 endpoints for the [DevToolbox Fake API](https://www.devtoolbox.co.in/tools/fake-api-generator): posts, comments, users, products, todos and authentication.

Deploy them to a scratch org or sandbox:

```bash
sf project deploy start --source-dir force-app --source-dir examples --target-org <your-org>
sf org assign permset --name FakeApi --target-org <your-org>
```

```apex
FakeApiGetPosts.Response posts = FakeApiCallout.getPosts();
System.debug(posts.data[0].title);
```

The examples do not compile with the unlocked package, because they have no `btcdev` namespace.
