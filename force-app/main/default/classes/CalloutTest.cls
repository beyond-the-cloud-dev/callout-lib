/**
 * @description Tests for the Callout class.
 * Copyright (c) 2027 Beyond The Cloud Sp. z o.o. (BeyondTheCloud.Dev)
 * Licensed under the MIT License (https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/LICENSE)
 *
 * v0.1.0
 **/
@IsTest(IsParallel=true)
private class CalloutTest {
    @IsTest
    static void getOn() {
        // Setup
        Callout.Mock.when(GetPostEndpoint.class).mock();

        // Test
        Callout.send(new GetPostEndpoint(), 1);

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/posts/1').get(), 'One GET request should be sent to the endpoint.');
    }

    @IsTest
    static void postOn() {
        // Setup
        Callout.Mock.when(CreatePostEndpoint.class).statusCodeCreated().mock();

        Post post = new Post();
        post.title = 'Hello';

        // Test
        Callout.send(new CreatePostEndpoint(), post);

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/posts').post(), 'One POST request should be sent to the endpoint.');
    }

    @IsTest
    static void putOn() {
        // Setup
        Callout.Mock.when(UpdatePostEndpoint.class).mock();

        Post post = new Post();
        post.id = 1;
        post.title = 'Updated';

        // Test
        Callout.send(new UpdatePostEndpoint(), post);

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/posts/1').put(), 'One PUT request should be sent to the endpoint.');
    }

    @IsTest
    static void patchOn() {
        // Setup
        Callout.Mock.when(PatchPostEndpoint.class).mock();

        Post post = new Post();
        post.id = 1;
        post.title = 'Patched';

        // Test
        Callout.send(new PatchPostEndpoint(), post);

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/posts/1').patch(), 'One PATCH request should be sent to the endpoint.');
    }

    @IsTest
    static void deleteOn() {
        // Setup
        Callout.Mock.when(DeletePostEndpoint.class).mock();

        // Test
        Callout.send(new DeletePostEndpoint(), 1);

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/posts/1').deletex(), 'One DELETE request should be sent to the endpoint.');
    }

    @IsTest
    static void pathParamIsUrlEncoded() {
        // Setup
        Callout.Mock.when(GetPostEndpoint.class).mock();

        // Test
        Callout.send(new GetPostEndpoint(), 'a b/c');

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/posts/a+b%2Fc').get(), 'The path param should be URL encoded.');
    }

    @IsTest
    static void queryParams() {
        // Setup
        Callout.Mock.when(SearchPostsEndpoint.class).body('[]').mock();

        SearchRequest request = new SearchRequest();
        request.keyword = 'apex';
        request.author = 'john';
        request.page = 2;

        // Test
        Callout.send(new SearchPostsEndpoint(), request);

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/posts?search=apex&author=john&page=2').get(), 'The query params should be added to the endpoint.');
    }

    @IsTest
    static void queryParamIsUrlEncoded() {
        // Setup
        Callout.Mock.when(SearchPostsEndpoint.class).body('[]').mock();

        SearchRequest request = new SearchRequest();
        request.keyword = 'hello world&more';

        // Test
        Callout.send(new SearchPostsEndpoint(), request);

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/posts?search=hello+world%26more').get(), 'The query param should be URL encoded.');
    }

    @IsTest
    static void queryParamWithNullValueIsSkipped() {
        // Setup
        Callout.Mock.when(SearchPostsEndpoint.class).body('[]').mock();

        SearchRequest request = new SearchRequest();
        request.keyword = 'apex';

        // Test
        Callout.send(new SearchPostsEndpoint(), request);

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/posts?search=apex').get(), 'The query params with null values should not be added to the endpoint.');
    }

    @IsTest
    static void endpointHeader() {
        // Setup
        Callout.Mock.when(GetPostEndpoint.class).mock();

        // Test
        Callout.send(new GetPostEndpoint(), 1);

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/posts/1').lastGet();
        Assert.areEqual('application/json', request.getHeader('Content-Type'), 'The endpoint header should be set on the request.');
    }

    @IsTest
    static void paramsHeader() {
        // Setup
        Callout.Mock.when(SearchPostsEndpoint.class).body('[]').mock();

        SearchRequest request = new SearchRequest();
        request.requestId = 'abc-123';

        // Test
        Callout.send(new SearchPostsEndpoint(), request);

        // Verify
        HttpRequest sentRequest = HttpMock.requestsTo('callout:TestApi/posts').lastGet();
        Assert.areEqual('abc-123', sentRequest.getHeader('X-Request-Id'), 'The params header should be set on the request.');
    }

    @IsTest
    static void paramsHeaderOverridesEndpointHeader() {
        // Setup
        Callout.Mock.when(SearchPostsEndpoint.class).body('[]').mock();

        SearchRequest request = new SearchRequest();
        request.accept = 'application/xml';

        // Test
        Callout.send(new SearchPostsEndpoint(), request);

        // Verify
        HttpRequest sentRequest = HttpMock.requestsTo('callout:TestApi/posts').lastGet();
        Assert.areEqual('application/xml', sentRequest.getHeader('Accept'), 'The params header should replace the endpoint header with the same name.');
    }

    @IsTest
    static void paramsHeaderWithNullValueIsSkipped() {
        // Setup
        Callout.Mock.when(SearchPostsEndpoint.class).body('[]').mock();

        // Test
        Callout.send(new SearchPostsEndpoint(), new SearchRequest());

        // Verify
        HttpRequest sentRequest = HttpMock.requestsTo('callout:TestApi/posts').lastGet();
        Assert.areEqual('application/json', sentRequest.getHeader('Accept'), 'The params header with a null value should not replace the endpoint header.');
    }

    @IsTest
    static void body() {
        // Setup
        Callout.Mock.when(CreatePostEndpoint.class).statusCodeCreated().mock();

        Post post = new Post();
        post.title = 'Hello';

        // Test
        Callout.send(new CreatePostEndpoint(), post);

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/posts').lastPost();
        Assert.areEqual(JSON.serialize(post), request.getBody(), 'The input should be serialized to JSON and sent as the body.');
    }

    @IsTest
    static void bodyAsString() {
        // Setup
        Callout.Mock.when(CreatePostEndpoint.class).statusCodeCreated().mock();

        String body = '{"title":"Hello"}';

        // Test
        Callout.send(new CreatePostEndpoint(), body);

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/posts').lastPost();
        Assert.areEqual(body, request.getBody(), 'The String input should be sent as the body without serialization.');
    }

    @IsTest
    static void bodyWithoutInput() {
        // Setup
        Callout.Mock.when(CreatePostEndpoint.class).statusCodeCreated().mock();

        // Test
        Callout.send(new CreatePostEndpoint());

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/posts').lastPost();
        Assert.isTrue(String.isBlank(request.getBody()), 'The body should not be set when there is no input.');
    }

    @IsTest
    static void bodyAsBlob() {
        // Setup
        Callout.Mock.when(UploadFileEndpoint.class).mock();

        // Test
        Callout.send(new UploadFileEndpoint(), Blob.valueOf('File content'));

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/files').lastPost();
        Assert.areEqual('File content', request.getBodyAsBlob().toString(), 'The Blob input should be sent as the body.');
    }

    @IsTest
    static void bodyDocument() {
        // Setup
        Callout.Mock.when(CreateXmlPostEndpoint.class).statusCodeCreated().mock();

        Dom.Document document = new Dom.Document();
        document.createRootElement('post', null, null).addChildElement('title', null, null).addTextNode('Hello');

        // Test
        Callout.send(new CreateXmlPostEndpoint(), document);

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/xml/posts').lastPost();
        Assert.areEqual('Hello', request.getBodyDocument().getRootElement().getChildElement('title', null).getText(), 'The XML document should be sent as the body.');
    }

    @IsTest
    static void compressed() {
        // Setup
        Callout.Mock.when(UploadFileEndpoint.class).mock();

        // Test
        Callout.send(new UploadFileEndpoint(), Blob.valueOf('File content'));

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/files').lastPost();
        Assert.isTrue(request.getCompressed(), 'The request should be compressed.');
    }

    @IsTest
    static void notCompressedByDefault() {
        // Setup
        Callout.Mock.when(GetPostEndpoint.class).mock();

        // Test
        Callout.send(new GetPostEndpoint(), 1);

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/posts/1').lastGet();
        Assert.isFalse(request.getCompressed(), 'The request should not be compressed by default.');
    }

    @IsTest
    static void clientCertificateName() {
        // Setup
        Callout.Mock.when(SecuredEndpoint.class).mock();

        Exception certificateException = null;

        // Test
        try {
            Callout.send(new SecuredEndpoint());
        } catch (CalloutException e) {
            certificateException = e;
        }

        // Verify
        Assert.isNotNull(certificateException, 'The exception should be thrown, because the certificate does not exist in the org.');
        Assert.areEqual(
            'Could not find client cert with dev name: \'TestCertificate\'',
            certificateException.getMessage(),
            'The certificate name from the endpoint config should be set on the request.'
        );
    }

    @IsTest
    static void responseType() {
        // Setup
        Callout.Mock.when(GetPostEndpoint.class).body('{"id":1,"title":"Hello"}').mock();

        // Test
        Post post = (Post) Callout.send(new GetPostEndpoint(), 1);

        // Verify
        Assert.areEqual(1, post.id, 'The response id should be deserialized.');
        Assert.areEqual('Hello', post.title, 'The response title should be deserialized.');
    }

    @IsTest
    static void responseTypeList() {
        // Setup
        Callout.Mock.when(GetPostsEndpoint.class).body('[{"id":1,"title":"First"},{"id":2,"title":"Second"}]').mock();

        // Test
        List<Post> posts = (List<Post>) Callout.send(new GetPostsEndpoint());

        // Verify
        Assert.areEqual(2, posts.size(), 'The response should be deserialized to a list.');
        Assert.areEqual('Second', posts[1].title, 'The response list items should be deserialized.');
    }

    @IsTest
    static void errorResponseIsDeserialized() {
        // Setup
        Callout.Mock.when(GetPostEndpoint.class).statusCodeNotFound().body('{"error":"Not Found"}').mock();

        // Test
        Post post = (Post) Callout.send(new GetPostEndpoint(), 1);

        // Verify
        Assert.isNotNull(post, 'The error response should be deserialized like a successful one.');
        Assert.isNull(post.id, 'The fields missing from the error body should be null.');
    }

    @IsTest
    static void calloutException() {
        // Setup
        Callout.Mock.when(GetPostEndpoint.class).throwsException(new CalloutException('Read timed out')).mock();

        Exception calloutException = null;

        // Test
        try {
            Callout.send(new GetPostEndpoint(), 1);
        } catch (CalloutException e) {
            calloutException = e;
        }

        // Verify
        Assert.isNotNull(calloutException, 'The callout exception should be thrown to the caller.');
        Assert.areEqual('Read timed out', calloutException.getMessage(), 'The exception message should match the expected one.');
    }

    @IsTest
    static void organizationIsQueriedOncePerTransaction() {
        // Setup
        Callout.Mock.when(GetPostEndpoint.class).mock();

        // Test
        Callout.send(new GetPostEndpoint(), 1);
        Callout.send(new GetPostEndpoint(), 2);

        // Verify
        Assert.areEqual(1, Limits.getQueries(), 'The organization should be queried only once per transaction.');
    }

    @IsTest
    static void orgMockDoesNotAnswerInTests() {
        // Setup
        Callout.Mock.when(GetPostEndpoint.class).body('{"id":1,"title":"HTTP mock"}').mock();

        // Test
        Post post = (Post) Callout.send(new GetPostEndpoint(), 1);

        // Verify
        Assert.areEqual('HTTP mock', post.title, 'The HTTP mock should answer, because org mocks never answer in Apex tests.');
    }

    @IsTest
    static void orgMockChaining() {
        // Setup
        Callout.OrgMock orgMock = Callout.OrgMock;

        // Test
        Callout.OrgMock chainedOrgMock = orgMock.name('Found')
            .statusCode(202)
            .statusCodeOk()
            .statusCodeCreated()
            .statusCodeNotFound()
            .statusCodeInternalServerError()
            .body(new Map<String, Object>{ 'id' => 1 })
            .header('X-Mock', 'true')
            .throwsException(new CalloutException('Read timed out'))
            .asDefault();

        // Verify
        Assert.areEqual(orgMock, chainedOrgMock, 'Every org mock method should return the same org mock, so the calls can be chained.');
    }

    public class TestApi implements Callout.Api {
        public Callout.ApiConfig config() {
            return Callout.ApiConfig.namedCredential('TestApi').description('Test API');
        }
    }

    public class GetPostEndpoint implements Callout.Endpoint, Callout.Parameterized, Callout.OrgMockable {
        public Callout.EndpointConfig config() {
            return Callout.EndpointConfig.description('Get Post').timeout(20000).getOn('/posts/{postId}').header('Content-Type', 'application/json').responseType(Post.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object postId) {
            return Callout.Params.path('postId', postId);
        }

        public List<Callout.OrgMock> orgMocks() {
            return new List<Callout.OrgMock>{ Callout.OrgMock.name('Found').statusCodeOk().body('{"id":1,"title":"Org mock"}').asDefault() };
        }
    }

    public class GetPostsEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.EndpointConfig.getOn('/posts').responseType(List<Post>.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class SearchPostsEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.EndpointConfig.getOn('/posts').header('Accept', 'application/json').responseType(List<Post>.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object input) {
            SearchRequest request = (SearchRequest) input;
            return Callout.Params
                .query('search', request.keyword)
                .query('author', request.author)
                .query('page', request.page)
                .header('X-Request-Id', request.requestId)
                .header('Accept', request.accept);
        }
    }

    public class CreatePostEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.EndpointConfig.postOn('/posts').header('Content-Type', 'application/json').requestType(Post.class).responseType(Post.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class UpdatePostEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.EndpointConfig.putOn('/posts/{postId}').requestType(Post.class).responseType(Post.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object input) {
            Post post = (Post) input;
            return Callout.Params.path('postId', post.id).body(post);
        }
    }

    public class PatchPostEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.EndpointConfig.patchOn('/posts/{postId}').requestType(Post.class).responseType(Post.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object input) {
            Post post = (Post) input;
            return Callout.Params.path('postId', post.id).body(post);
        }
    }

    public class DeletePostEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.EndpointConfig.deleteOn('/posts/{postId}').responseType(Post.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object postId) {
            return Callout.Params.path('postId', postId);
        }
    }

    public class SecuredEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.EndpointConfig.getOn('/secured').clientCertificateName('TestCertificate').responseType(Post.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class UploadFileEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.EndpointConfig.postOn('/files').compressed().responseType(Post.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object file) {
            return Callout.Params.bodyAsBlob((Blob) file);
        }
    }

    public class CreateXmlPostEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.EndpointConfig.postOn('/xml/posts').header('Content-Type', 'application/xml').responseType(Post.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object document) {
            return Callout.Params.bodyDocument((Dom.Document) document);
        }
    }

    public class SearchRequest {
        public String keyword;
        public String author;
        public Integer page;
        public String requestId;
        public String accept;
    }

    public class Post {
        public Integer id;
        public String title;
    }
}
