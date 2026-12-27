/**
 * @description Tests for the Callout class.
 * Copyright (c) 2027 Beyond The Cloud Sp. z o.o. (BeyondTheCloud.Dev)
 * Licensed under the MIT License (https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/LICENSE)
 *
 * v0.1.0
 *
 * PMD False Positives:
 * - ApexDoc: Test endpoints and APIs are self-documented.
 * - CyclomaticComplexity: It is a library and we tried to put everything into ONE test class
 * - ApexUnitTestClassShouldHaveRunAs: Callouts do not depend on the running user
 * - EmptyStatementBlock: Test endpoints implement interface methods they do not need
 **/
@SuppressWarnings('PMD.ApexDoc,PMD.CyclomaticComplexity,PMD.ApexUnitTestClassShouldHaveRunAs,PMD.EmptyStatementBlock')
@IsTest(IsParallel=true)
private class CalloutTest {
    @IsTest
    static void getOn() {
        // Setup
        Callout.mock(GetPostEndpoint.class);

        // Test
        Callout.send(new GetPostEndpoint(), 1);

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/posts/1').get(), 'One GET request should be sent to the endpoint.');
    }

    @IsTest
    static void postOn() {
        // Setup
        Callout.mock(CreatePostEndpoint.class).statusCodeCreated();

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
        Callout.mock(UpdatePostEndpoint.class);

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
        Callout.mock(PatchPostEndpoint.class);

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
        Callout.mock(DeletePostEndpoint.class);

        // Test
        Callout.send(new DeletePostEndpoint(), 1);

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/posts/1').deletex(), 'One DELETE request should be sent to the endpoint.');
    }

    @IsTest
    static void pathParamIsUrlEncoded() {
        // Setup
        Callout.mock(GetPostEndpoint.class);

        // Test
        Callout.send(new GetPostEndpoint(), 'a b/c');

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/posts/a%20b%2Fc').get(), 'The path param should be URL encoded, with a space as %20.');
    }

    @IsTest
    static void pathPlaceholderWithoutValueThrows() {
        // Setup
        Callout.mock(GetPostCommentsEndpoint.class);

        IllegalArgumentException missingValue = null;

        // Test
        try {
            Callout.send(new GetPostCommentsEndpoint());
        } catch (IllegalArgumentException e) {
            missingValue = e;
        }

        // Verify
        Assert.isNotNull(missingValue, 'A path placeholder without a value should throw.');
        Assert.isTrue(missingValue.getMessage().contains('{postId}'), 'The exception message should name the placeholder.');
    }

    @IsTest
    static void pathParamWithNullValueThrows() {
        // Setup
        Callout.mock(GetPostEndpoint.class);

        IllegalArgumentException missingValue = null;

        // Test
        try {
            Callout.send(new GetPostEndpoint(), null);
        } catch (IllegalArgumentException e) {
            missingValue = e;
        }

        // Verify
        Assert.isNotNull(missingValue, 'A path param with a null value should throw.');
    }

    @IsTest
    static void pathParamWithEmptyValueThrows() {
        // Setup
        Callout.mock(GetPostEndpoint.class);

        IllegalArgumentException invalidValue = null;

        // Test
        try {
            Callout.send(new GetPostEndpoint(), '');
        } catch (IllegalArgumentException e) {
            invalidValue = e;
        }

        // Verify
        Assert.isNotNull(invalidValue, 'A path param with an empty value should throw.');
        Assert.areEqual(
            'Invalid value "" for the path placeholder {postId} in /posts/{postId}.',
            invalidValue.getMessage(),
            'The exception message should name the value and the placeholder.'
        );
        Assert.areEqual(0, HttpMock.requestsTo('callout:TestApi/posts/').get(), 'No request should be sent.');
    }

    @IsTest
    static void pathParamWithBlankValueThrows() {
        // Setup
        Callout.mock(GetPostEndpoint.class);

        IllegalArgumentException invalidValue = null;

        // Test
        try {
            Callout.send(new GetPostEndpoint(), '   ');
        } catch (IllegalArgumentException e) {
            invalidValue = e;
        }

        // Verify
        Assert.isNotNull(invalidValue, 'A path param with a blank value should throw.');
        Assert.areEqual(
            'Invalid value "   " for the path placeholder {postId} in /posts/{postId}.',
            invalidValue.getMessage(),
            'The exception message should name the value and the placeholder.'
        );
    }

    @IsTest
    static void pathParamWithDotValueThrows() {
        // Setup
        Callout.mock(GetPostEndpoint.class);

        IllegalArgumentException invalidValue = null;

        // Test
        try {
            Callout.send(new GetPostEndpoint(), '.');
        } catch (IllegalArgumentException e) {
            invalidValue = e;
        }

        // Verify
        Assert.isNotNull(invalidValue, 'A path param with the value . should throw, because it would point to the parent path.');
        Assert.areEqual(
            'Invalid value "." for the path placeholder {postId} in /posts/{postId}.',
            invalidValue.getMessage(),
            'The exception message should name the value and the placeholder.'
        );
    }

    @IsTest
    static void pathParamWithDoubleDotValueThrows() {
        // Setup
        Callout.mock(GetPostEndpoint.class);

        IllegalArgumentException invalidValue = null;

        // Test
        try {
            Callout.send(new GetPostEndpoint(), '..');
        } catch (IllegalArgumentException e) {
            invalidValue = e;
        }

        // Verify
        Assert.isNotNull(invalidValue, 'A path param with the value .. should throw, because it would point to another resource.');
        Assert.areEqual(
            'Invalid value ".." for the path placeholder {postId} in /posts/{postId}.',
            invalidValue.getMessage(),
            'The exception message should name the value and the placeholder.'
        );
    }

    @IsTest
    static void pathParamWithDots() {
        // Setup
        Callout.mock(GetPostEndpoint.class);

        // Test
        Callout.send(new GetPostEndpoint(), 'v1.2');

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/posts/v1.2').get(), 'A path param that only contains dots should be sent.');
    }

    @IsTest
    static void pathParamWithBlankValueThrowsWhenMuted() {
        // Setup
        Callout.mock(TrackPostViewEndpoint.class);

        IllegalArgumentException invalidValue = null;

        // Test
        try {
            Callout.send(new TrackPostViewEndpoint(), '');
        } catch (IllegalArgumentException e) {
            invalidValue = e;
        }

        // Verify
        Assert.isNotNull(invalidValue, 'A path param with a blank value should throw, even when the endpoint mutes exceptions.');
    }

    @IsTest
    static void pathParamWithoutPlaceholderIsIgnored() {
        // Setup
        Callout.mock(GetAuthorEndpoint.class);

        AuthorRequest request = new AuthorRequest();
        request.authorId = '7';
        request.postId = '';

        // Test
        Callout.send(new GetAuthorEndpoint(), request);

        // Verify
        Assert.areEqual(
            1,
            HttpMock.requestsTo('callout:TestApi/authors/7').get(),
            'A path param without a placeholder in the path should be ignored, even when its value is blank.'
        );
    }

    @IsTest
    static void pathParamNumberIsSentAsPlainDigits() {
        // Setup
        Callout.mock(GetPostEndpoint.class);

        // Test
        Callout.send(new GetPostEndpoint(), Decimal.valueOf('1E+3'));

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/posts/1000').get(), 'A number in the path should be sent as plain digits, never in scientific notation.');
    }

    @IsTest
    static void pathWithoutLeadingSlash() {
        // Setup
        Callout.mock(GetCategoriesEndpoint.class);

        // Test
        Callout.send(new GetCategoriesEndpoint());

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/categories').get(), 'The leading slash should be added to the path.');
    }

    @IsTest
    static void endpointWithoutMethodThrows() {
        // Setup
        IllegalArgumentException missingMethod = null;

        // Test
        try {
            Callout.send(new GetDraftsEndpoint());
        } catch (IllegalArgumentException e) {
            missingMethod = e;
        }

        // Verify
        Assert.isNotNull(missingMethod, 'An endpoint without a method and path should throw.');
        Assert.areEqual(
            'Missing method and path in the endpoint config. Call getOn(), postOn(), putOn(), patchOn() or deleteOn().',
            missingMethod.getMessage(),
            'The exception message should say how to set the method and path.'
        );
    }

    @IsTest
    static void queryParams() {
        // Setup
        Callout.mock(SearchPostsEndpoint.class).body('[]');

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
        Callout.mock(SearchPostsEndpoint.class).body('[]');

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
        Callout.mock(SearchPostsEndpoint.class).body('[]');

        SearchRequest request = new SearchRequest();
        request.keyword = 'apex';

        // Test
        Callout.send(new SearchPostsEndpoint(), request);

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/posts?search=apex').get(), 'The query params with null values should not be added to the endpoint.');
    }

    @IsTest
    static void queryParamsWithQueryStringInPath() {
        // Setup
        Callout.mock(GetPublishedPostsEndpoint.class).body('[]');

        // Test
        Callout.send(new GetPublishedPostsEndpoint(), 'apex');

        // Verify
        Assert.areEqual(
            1,
            HttpMock.requestsTo('callout:TestApi/posts?status=published&search=apex').get(),
            'The query params should be joined to the query string in the path with &.'
        );
    }

    @IsTest
    static void queryParamNumberIsSentAsPlainDigits() {
        // Setup
        Callout.mock(GetTopPostsEndpoint.class).body('[]');

        Double minScore = 12345678.9;

        // Test
        Callout.send(new GetTopPostsEndpoint(), minScore);

        // Verify
        Assert.areEqual(
            1,
            HttpMock.requestsTo('callout:TestApi/posts/top?minScore=12345678.9').get(),
            'A number in the query should be sent as plain digits, never in scientific notation.'
        );
    }

    @IsTest
    static void apiQueryParam() {
        // Setup
        Callout.mock(GetRatesEndpoint.class);

        // Test
        Callout.send(new GetRatesEndpoint());

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/rates?version=2&format=json').get(), 'The API query params should be added to the endpoint.');
    }

    @IsTest
    static void paramsQueryParamOverridesApiQueryParam() {
        // Setup
        Callout.mock(ExportRatesEndpoint.class);

        // Test
        Callout.send(new ExportRatesEndpoint(), 'csv');

        // Verify
        Assert.areEqual(
            1,
            HttpMock.requestsTo('callout:TestApi/rates/export?version=2&format=csv').get(),
            'The query param from the params should replace the API query param with the same name.'
        );
    }

    @IsTest
    static void paramsReturningNull() {
        // Setup
        Callout.mock(GetFeedEndpoint.class);

        // Test
        Callout.send(new GetFeedEndpoint(), 'apex');

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/feed').get(), 'The request should be sent without params when params() returns null.');
    }

    @IsTest
    static void endpointHeader() {
        // Setup
        Callout.mock(GetPostEndpoint.class);

        // Test
        Callout.send(new GetPostEndpoint(), 1);

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/posts/1').lastGet();
        Assert.areEqual('application/json', request.getHeader('Content-Type'), 'The endpoint header should be set on the request.');
    }

    @IsTest
    static void paramsHeader() {
        // Setup
        Callout.mock(SearchPostsEndpoint.class).body('[]');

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
        Callout.mock(SearchPostsEndpoint.class).body('[]');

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
        Callout.mock(SearchPostsEndpoint.class).body('[]');

        // Test
        Callout.send(new SearchPostsEndpoint(), new SearchRequest());

        // Verify
        HttpRequest sentRequest = HttpMock.requestsTo('callout:TestApi/posts').lastGet();
        Assert.areEqual('application/json', sentRequest.getHeader('Accept'), 'The params header with a null value should not replace the endpoint header.');
    }

    @IsTest
    static void apiHeader() {
        // Setup
        Callout.mock(GetProfileEndpoint.class);

        // Test
        Callout.send(new GetProfileEndpoint());

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/profile').lastGet();
        Assert.areEqual('client-42', request.getHeader('X-Client-Id'), 'The API header should be set on the request.');
    }

    @IsTest
    static void endpointHeaderOverridesApiHeader() {
        // Setup
        Callout.mock(GetXmlProfileEndpoint.class);

        // Test
        Callout.send(new GetXmlProfileEndpoint());

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/profile.xml').lastGet();
        Assert.areEqual('application/xml', request.getHeader('Accept'), 'The endpoint header should replace the API header with the same name.');
        Assert.areEqual('client-42', request.getHeader('X-Client-Id'), 'The other API headers should still be set.');
    }

    @IsTest
    static void body() {
        // Setup
        Callout.mock(CreatePostEndpoint.class).statusCodeCreated();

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
        Callout.mock(CreatePostEndpoint.class).statusCodeCreated();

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
        Callout.mock(CreatePostEndpoint.class).statusCodeCreated();

        // Test
        Callout.send(new CreatePostEndpoint());

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/posts').lastPost();
        Assert.isTrue(String.isBlank(request.getBody()), 'The body should not be set when there is no input.');
    }

    @IsTest
    static void bodyAsBlob() {
        // Setup
        Callout.mock(UploadFileEndpoint.class);

        // Test
        Callout.send(new UploadFileEndpoint(), Blob.valueOf('File content'));

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/files').lastPost();
        Assert.areEqual('File content', request.getBodyAsBlob().toString(), 'The Blob input should be sent as the body.');
    }

    @IsTest
    static void bodyDocument() {
        // Setup
        Callout.mock(CreateXmlPostEndpoint.class).statusCodeCreated();

        Dom.Document document = new Dom.Document();
        document.createRootElement('post', null, null).addChildElement('title', null, null).addTextNode('Hello');

        // Test
        Callout.send(new CreateXmlPostEndpoint(), document);

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/xml/posts').lastPost();
        Assert.areEqual('Hello', request.getBodyDocument().getRootElement().getChildElement('title', null).getText(), 'The XML document should be sent as the body.');
    }

    @IsTest
    static void bodyAsForm() {
        // Setup
        Callout.mock(RequestTokenEndpoint.class);

        Map<String, Object> form = new Map<String, Object>{
            'grant_type' => 'client_credentials',
            'scope' => 'read write',
            'redirect_uri' => 'https://app.example.com/callback?state=a&b',
            'user[name]' => 'John Smith',
            'max_age' => 3600
        };

        // Test
        Callout.send(new RequestTokenEndpoint(), form);

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/oauth/token').lastPost();
        Assert.areEqual(
            'grant_type=client_credentials&scope=read+write&redirect_uri=https%3A%2F%2Fapp.example.com%2Fcallback%3Fstate%3Da%26b&user%5Bname%5D=John+Smith&max_age=3600',
            request.getBody(),
            'The form fields should be URL-encoded and joined with &.'
        );
    }

    @IsTest
    static void bodyAsFormSkipsNullValues() {
        // Setup
        Callout.mock(RequestTokenEndpoint.class);

        // Test
        Callout.send(new RequestTokenEndpoint(), new Map<String, Object>{ 'grant_type' => 'client_credentials', 'scope' => null });

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/oauth/token').lastPost();
        Assert.areEqual('grant_type=client_credentials', request.getBody(), 'A form field with a null value should be skipped.');
    }

    @IsTest
    static void bodyAsFormNumberIsSentAsPlainDigits() {
        // Setup
        Callout.mock(RequestTokenEndpoint.class);

        // Test
        Callout.send(new RequestTokenEndpoint(), new Map<String, Object>{ 'max_age' => Decimal.valueOf('3.6E+3') });

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/oauth/token').lastPost();
        Assert.areEqual('max_age=3600', request.getBody(), 'A number in the form should be sent as plain digits, never in scientific notation.');
    }

    @IsTest
    static void bodyAsFormWithoutFields() {
        // Setup
        Callout.mock(RequestTokenEndpoint.class);

        // Test
        Callout.send(new RequestTokenEndpoint(), null);

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/oauth/token').lastPost();
        Assert.isTrue(String.isBlank(request.getBody()), 'A null form should be sent as an empty body.');
    }

    @IsTest
    static void compressed() {
        // Setup
        Callout.mock(UploadFileEndpoint.class);

        // Test
        Callout.send(new UploadFileEndpoint(), Blob.valueOf('File content'));

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/files').lastPost();
        Assert.isTrue(request.getCompressed(), 'The request should be compressed.');
    }

    @IsTest
    static void notCompressedByDefault() {
        // Setup
        Callout.mock(GetPostEndpoint.class);

        // Test
        Callout.send(new GetPostEndpoint(), 1);

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/posts/1').lastGet();
        Assert.isFalse(request.getCompressed(), 'The request should not be compressed by default.');
    }

    @IsTest
    static void clientCertificateName() {
        // Setup
        Callout.mock(SecuredEndpoint.class);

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
    static void apiClientCertificateName() {
        // Setup
        Callout.mock(GetPaymentsEndpoint.class);

        Exception certificateException = null;

        // Test
        try {
            Callout.send(new GetPaymentsEndpoint());
        } catch (CalloutException e) {
            certificateException = e;
        }

        // Verify
        Assert.isNotNull(certificateException, 'The exception should be thrown, because the certificate does not exist in the org.');
        Assert.areEqual(
            'Could not find client cert with dev name: \'PaymentsCertificate\'',
            certificateException.getMessage(),
            'The certificate name from the API config should be set on the request.'
        );
    }

    @IsTest
    static void endpointClientCertificateNameOverridesApi() {
        // Setup
        Callout.mock(GetPayoutsEndpoint.class);

        Exception certificateException = null;

        // Test
        try {
            Callout.send(new GetPayoutsEndpoint());
        } catch (CalloutException e) {
            certificateException = e;
        }

        // Verify
        Assert.isNotNull(certificateException, 'The exception should be thrown, because the certificate does not exist in the org.');
        Assert.areEqual(
            'Could not find client cert with dev name: \'PayoutsCertificate\'',
            certificateException.getMessage(),
            'The certificate name from the endpoint config should replace the one from the API config.'
        );
    }

    @IsTest
    static void successResponseType() {
        // Setup
        Callout.mock(GetPostEndpoint.class).body('{"id":1,"title":"Hello"}');

        // Test
        Post post = (Post) Callout.send(new GetPostEndpoint(), 1).body();

        // Verify
        Assert.areEqual(1, post.id, 'The response id should be deserialized.');
        Assert.areEqual('Hello', post.title, 'The response title should be deserialized.');
    }

    @IsTest
    static void successResponseTypeList() {
        // Setup
        Callout.mock(GetPostsEndpoint.class).body('[{"id":1,"title":"First"},{"id":2,"title":"Second"}]');

        // Test
        List<Post> posts = (List<Post>) Callout.send(new GetPostsEndpoint()).body();

        // Verify
        Assert.areEqual(2, posts.size(), 'The response should be deserialized to a list.');
        Assert.areEqual('Second', posts[1].title, 'The response list items should be deserialized.');
    }

    @IsTest
    static void successResponseTypeMap() {
        // Setup
        Callout.mock(GetSettingsEndpoint.class).body('{"theme":"dark"}');

        // Test
        Map<String, Object> settings = (Map<String, Object>) Callout.send(new GetSettingsEndpoint()).body();

        // Verify
        Assert.areEqual('dark', settings?.get('theme'), 'The response should be deserialized into an untyped map.');
    }

    @IsTest
    static void successResponseTypeListOfObjects() {
        // Setup
        Callout.mock(GetTagsEndpoint.class).body('["apex","lwc"]');

        // Test
        List<Object> tags = (List<Object>) Callout.send(new GetTagsEndpoint()).body();

        // Verify
        Assert.areEqual(new List<Object>{ 'apex', 'lwc' }, tags, 'The response should be deserialized into an untyped list.');
    }

    @IsTest
    static void successResponseTypeObject() {
        // Setup
        Callout.mock(PingEndpoint.class).body('"pong"');

        // Test
        Object body = Callout.send(new PingEndpoint()).body();

        // Verify
        Assert.areEqual('pong', body, 'The response should be deserialized into an untyped value.');
    }

    @IsTest
    static void emptyResponseBody() {
        // Setup
        Callout.mock(DeletePostEndpoint.class).statusCodeNoContent().body('');

        // Test
        Object body = Callout.send(new DeletePostEndpoint(), 1).body();

        // Verify
        Assert.isNull(body, 'An empty response body should be returned as null.');
    }

    @IsTest
    static void withoutSuccessResponseType() {
        // Setup
        Callout.mock(UploadFileEndpoint.class).body('{"id":1}');

        // Test
        Object body = Callout.send(new UploadFileEndpoint(), Blob.valueOf('File content')).body();

        // Verify
        Assert.isNull(body, 'The body should be null when the endpoint has no success response type.');
    }

    @IsTest
    static void responseBodyAsMap() {
        // Setup
        Callout.mock(GetPostEndpoint.class).body('{"id":1,"title":"Hello"}');

        // Test
        Map<String, Object> post = Callout.send(new GetPostEndpoint(), 1).bodyAsMap();

        // Verify
        Assert.areEqual('Hello', post?.get('title'), 'The body should be deserialized into an untyped map.');
    }

    @IsTest
    static void responseBodyAsMapOfEmptyBody() {
        // Setup
        Callout.mock(DeletePostEndpoint.class).statusCodeNoContent().body('');

        // Test
        Map<String, Object> body = Callout.send(new DeletePostEndpoint(), 1).bodyAsMap();

        // Verify
        Assert.isNull(body, 'An empty response body should be returned as a null map.');
    }

    @IsTest
    static void responseBodyAsMapOfJsonArray() {
        // Setup
        Callout.mock(GetPostsEndpoint.class).body('[{"id":1}]');
        Callout.Response response = Callout.send(new GetPostsEndpoint());

        TypeException typeException = null;

        // Test
        try {
            response.bodyAsMap();
        } catch (TypeException e) {
            typeException = e;
        }

        // Verify
        Assert.isNotNull(typeException, 'A JSON array should not be returned as a map.');
    }

    @IsTest
    static void responseBodyAsBlob() {
        // Setup
        Callout.mock(DownloadFileEndpoint.class).contentTypePdf().body(Blob.valueOf('%PDF-1.4'));

        // Test
        Blob file = Callout.send(new DownloadFileEndpoint()).bodyAsBlob();

        // Verify
        Assert.areEqual('%PDF-1.4', file?.toString(), 'The body should be returned as a blob.');
    }

    @IsTest
    static void httpResponse() {
        // Setup
        Callout.mock(CreatePostEndpoint.class).statusCodeCreated().header('Location', '/posts/7');

        // Test
        HttpResponse response = Callout.send(new CreatePostEndpoint(), new Post()).httpResponse();

        // Verify
        Assert.areEqual(201, response?.getStatusCode(), 'The raw response should have the status code.');
        Assert.areEqual('/posts/7', response?.getHeader('Location'), 'The raw response should have the headers.');
    }

    @IsTest
    static void httpResponseOfBodyThatIsNotJson() {
        // Setup
        Callout.mock(GetPostEndpoint.class).contentTypeHtml().body('<html>Maintenance</html>');

        // Test
        Callout.Response response = Callout.send(new GetPostEndpoint(), 1);

        // Verify
        Assert.areEqual('<html>Maintenance</html>', response.httpResponse()?.getBody(), 'A body that is not JSON should still be readable from the raw response.');
    }

    @IsTest
    static void responseBodyThatIsNotJsonThrows() {
        // Setup
        Callout.mock(GetPostEndpoint.class).contentTypeHtml().body('<html>Maintenance</html>');
        Callout.Response response = Callout.send(new GetPostEndpoint(), 1);

        JSONException jsonException = null;

        // Test
        try {
            response.body();
        } catch (JSONException e) {
            jsonException = e;
        }

        // Verify
        Assert.isNotNull(jsonException, 'A body that is not JSON should throw when it is read as the success response type.');
    }

    @IsTest
    static void errorResponseThrows() {
        // Setup
        Callout.mock(GetPostEndpoint.class).statusCodeNotFound().body('{"message":"Post not found."}');

        Callout.ErrorResponseException errorResponse = null;

        // Test
        try {
            Callout.send(new GetPostEndpoint(), 1);
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.areEqual(404, errorResponse?.statusCode(), 'The error response should be thrown with its status code.');
    }

    @IsTest
    static void errorResponseExceptionMessage() {
        // Setup
        Callout.mock(GetPostEndpoint.class).statusCodeNotFound().body('{"message":"Post not found."}');

        Callout.ErrorResponseException errorResponse = null;

        // Test
        try {
            Callout.send(new GetPostEndpoint(), 1);
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.isNotNull(errorResponse, 'The error response should be thrown.');
        Assert.isTrue(errorResponse.getMessage().contains('404'), 'The exception message should contain the status code.');
        Assert.isTrue(errorResponse.getMessage().contains('{"message":"Post not found."}'), 'The exception message should contain the response body.');
    }

    @IsTest
    static void errorResponseExceptionMessageOfLongBody() {
        // Setup
        String body = 'x'.repeat(5000);
        Callout.mock(GetPostEndpoint.class).statusCodeInternalServerError().body(body);

        Callout.ErrorResponseException errorResponse = null;

        // Test
        try {
            Callout.send(new GetPostEndpoint(), 1);
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.isNotNull(errorResponse, 'The error response should be thrown.');
        Assert.areEqual('Status code 500: ' + 'x'.repeat(997) + '...', errorResponse.getMessage(), 'The response body in the exception message should be cut to 1,000 characters.');
        Assert.areEqual(body, errorResponse.response().getBody(), 'The full body should stay available on the response.');
    }

    @IsTest
    static void apiErrorResponseType() {
        // Setup
        Callout.mock(GetPostEndpoint.class).statusCodeInternalServerError().body('{"message":"Server Error"}');

        Callout.ErrorResponseException errorResponse = null;

        // Test
        try {
            Callout.send(new GetPostEndpoint(), 1);
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.isInstanceOfType(errorResponse?.error(), ApiError.class, 'The error body should be deserialized into the error response type of the API.');
        Assert.areEqual('Server Error', ((ApiError) errorResponse.error()).message, 'The error body fields should be deserialized.');
    }

    @IsTest
    static void endpointErrorResponseTypeOverridesApi() {
        // Setup
        Callout.mock(CreatePostEndpoint.class).statusCodeBadRequest().body('{"errors":["Title is required."]}');

        Callout.ErrorResponseException errorResponse = null;

        // Test
        try {
            Callout.send(new CreatePostEndpoint(), new Post());
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.isInstanceOfType(errorResponse?.error(), ValidationError.class, 'The error response type of the endpoint should replace the one of the API.');
    }

    @IsTest
    static void errorResponseTypeMap() {
        // Setup
        Callout.mock(GetSettingsEndpoint.class).statusCodeInternalServerError().body('{"code":"E42"}');

        Callout.ErrorResponseException errorResponse = null;

        // Test
        try {
            Callout.send(new GetSettingsEndpoint());
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.isInstanceOfType(errorResponse?.error(), Map<String, Object>.class, 'The error body should be deserialized into an untyped map.');
        Assert.areEqual('E42', ((Map<String, Object>) errorResponse.error()).get('code'), 'The error body fields should be readable from the map.');
    }

    @IsTest
    static void responseTypeForErrorCode() {
        // Setup
        Callout.mock(CreatePostEndpoint.class).statusCode(409).body('{"existingPostId":7}');

        Callout.ErrorResponseException errorResponse = null;

        // Test
        try {
            Callout.send(new CreatePostEndpoint(), new Post());
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.isInstanceOfType(errorResponse?.error(), DuplicatePost.class, 'The response type for the status code should replace the error response type.');
    }

    @IsTest
    static void responseTypeForSuccessCode() {
        // Setup
        Callout.mock(CreatePostEndpoint.class).statusCodeAccepted().body('{"jobId":"J-1"}');

        // Test
        Object body = Callout.send(new CreatePostEndpoint(), new Post()).body();

        // Verify
        Assert.isInstanceOfType(body, Job.class, 'The response type for the status code should replace the success response type.');
    }

    @IsTest
    static void apiResponseTypeForErrorCode() {
        // Setup
        Callout.mock(CreateImportEndpoint.class).statusCode(429).body('{"retryAfter":30}');

        Callout.ErrorResponseException errorResponse = null;

        // Test
        try {
            Callout.send(new CreateImportEndpoint());
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.isInstanceOfType(errorResponse?.error(), RateLimit.class, 'The API response type for the status code should replace the error response type of the endpoint.');
    }

    @IsTest
    static void apiResponseTypeForSuccessCode() {
        // Setup
        Callout.mock(CreateImportEndpoint.class).statusCodeAccepted().body('{"jobId":"J-1"}');

        // Test
        Object body = Callout.send(new CreateImportEndpoint()).body();

        // Verify
        Assert.isInstanceOfType(body, Job.class, 'The API response type for the status code should replace the success response type of the endpoint.');
    }

    @IsTest
    static void endpointResponseTypeForCodeOverridesApi() {
        // Setup
        Callout.mock(CreateExportEndpoint.class).statusCode(429).body('{"maxExports":5}');

        Callout.ErrorResponseException errorResponse = null;

        // Test
        try {
            Callout.send(new CreateExportEndpoint());
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.isInstanceOfType(errorResponse?.error(), ExportLimit.class, 'The endpoint response type for the status code should replace the one of the API.');
    }

    @IsTest
    static void errorResponseWithoutJsonBody() {
        // Setup
        Callout.mock(GetPostEndpoint.class).statusCodeBadGateway().contentTypeHtml().body('<html>Bad Gateway</html>');

        Callout.ErrorResponseException errorResponse = null;

        // Test
        try {
            Callout.send(new GetPostEndpoint(), 1);
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.isNotNull(errorResponse, 'The error response should be thrown, even when its body is not JSON.');
        Assert.isNull(errorResponse.error(), 'The error should be null, because the body cannot be deserialized.');
        Assert.areEqual('<html>Bad Gateway</html>', errorResponse.response().getBody(), 'The raw body should stay available on the response.');
    }

    @IsTest
    static void calloutException() {
        // Setup
        Callout.mock(GetPostEndpoint.class).throwsException(new CalloutException('Read timed out'));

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
    static void errorResponseIsLoggedByDefault() {
        // Setup
        TestLogger logger = new TestLogger();
        Callout.loggerLoader.logger = logger;
        Callout.mock(GetPostEndpoint.class).statusCodeNotFound();

        Exception errorResponse = null;

        // Test
        try {
            Callout.send(new GetPostEndpoint(), 1);
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.isNotNull(errorResponse, 'The error response should be thrown.');
        Assert.areEqual(1, logger.results.size(), 'The error response should be logged by default.');
        Assert.areEqual(404, logger.results[0].response().getStatusCode(), 'The logged result should hold the error response.');
    }

    @IsTest
    static void calloutExceptionIsLoggedByDefault() {
        // Setup
        TestLogger logger = new TestLogger();
        Callout.loggerLoader.logger = logger;
        Callout.mock(GetPostEndpoint.class).throwsException(new CalloutException('Read timed out'));

        Exception calloutException = null;

        // Test
        try {
            Callout.send(new GetPostEndpoint(), 1);
        } catch (CalloutException e) {
            calloutException = e;
        }

        // Verify
        Assert.isNotNull(calloutException, 'The callout exception should be thrown.');
        Assert.areEqual(1, logger.results.size(), 'The callout exception should be logged by default.');
        Assert.areEqual('Read timed out', logger.results[0].exception().getMessage(), 'The logged result should hold the callout exception.');
    }

    @IsTest
    static void successResponseIsNotLoggedByDefault() {
        // Setup
        TestLogger logger = new TestLogger();
        Callout.loggerLoader.logger = logger;
        Callout.mock(GetPostEndpoint.class);

        // Test
        Callout.send(new GetPostEndpoint(), 1);

        // Verify
        Assert.areEqual(0, logger.results.size(), 'A successful response should not be logged by default.');
    }

    @IsTest
    static void endpointLogAll() {
        // Setup
        TestLogger logger = new TestLogger();
        Callout.loggerLoader.logger = logger;
        Callout.mock(GetCommentsEndpoint.class);

        // Test
        Callout.send(new GetCommentsEndpoint());

        // Verify
        Assert.areEqual(1, logger.results.size(), 'The successful response should be logged, because the endpoint logs all callouts.');
        Assert.areEqual(200, logger.results[0].response().getStatusCode(), 'The logged result should hold the successful response.');
    }

    @IsTest
    static void apiLogAll() {
        // Setup
        TestLogger logger = new TestLogger();
        Callout.loggerLoader.logger = logger;
        Callout.mock(GetAuditEntriesEndpoint.class);

        // Test
        Callout.send(new GetAuditEntriesEndpoint());

        // Verify
        Assert.areEqual(1, logger.results.size(), 'The successful response should be logged, because the API logs all callouts.');
    }

    @IsTest
    static void endpointLoggingOverridesApi() {
        // Setup
        TestLogger logger = new TestLogger();
        Callout.loggerLoader.logger = logger;
        Callout.mock(GetAuditSummaryEndpoint.class);

        // Test
        Callout.send(new GetAuditSummaryEndpoint());

        // Verify
        Assert.areEqual(0, logger.results.size(), 'The endpoint should log only errors, although its API logs all callouts.');
    }

    @IsTest
    static void logNothing() {
        // Setup
        TestLogger logger = new TestLogger();
        Callout.loggerLoader.logger = logger;
        Callout.mock(LoginEndpoint.class).statusCodeUnauthorized();

        Exception errorResponse = null;

        // Test
        try {
            Callout.send(new LoginEndpoint());
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.isNotNull(errorResponse, 'The error response should be thrown.');
        Assert.areEqual(0, logger.results.size(), 'Nothing should be logged, not even an error response.');
    }

    @IsTest
    static void apiLogErrors() {
        // Setup
        TestLogger logger = new TestLogger();
        Callout.loggerLoader.logger = logger;
        Callout.mock(GetReportEndpoint.class);

        // Test
        Callout.send(new GetReportEndpoint());

        // Verify
        Assert.areEqual(0, logger.results.size(), 'A successful response should not be logged, because the API logs only errors.');
    }

    @IsTest
    static void apiLogNothing() {
        // Setup
        TestLogger logger = new TestLogger();
        Callout.loggerLoader.logger = logger;
        Callout.mock(GetHealthEndpoint.class).statusCodeInternalServerError();

        Exception errorResponse = null;

        // Test
        try {
            Callout.send(new GetHealthEndpoint());
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.isNotNull(errorResponse, 'The error response should be thrown.');
        Assert.areEqual(0, logger.results.size(), 'Nothing should be logged, because the API logs nothing.');
    }

    @IsTest
    static void endpointMuteExceptions() {
        // Setup
        Callout.mock(TrackEventEndpoint.class).statusCodeInternalServerError();

        // Test
        Object body = Callout.send(new TrackEventEndpoint()).body();

        // Verify
        Assert.isNull(body, 'The error response should be muted, so its body is null instead of thrown.');
    }

    @IsTest
    static void apiMuteExceptions() {
        // Setup
        Callout.mock(GetStatsEndpoint.class).statusCodeInternalServerError();

        // Test
        Object body = Callout.send(new GetStatsEndpoint()).body();

        // Verify
        Assert.isNull(body, 'The error response should be muted, so its body is null, because the API mutes exceptions.');
    }

    @IsTest
    static void muteExceptionsMutesCalloutException() {
        // Setup
        Callout.mock(TrackEventEndpoint.class).throwsException(new CalloutException('Read timed out'));

        // Test
        Object body = Callout.send(new TrackEventEndpoint()).body();

        // Verify
        Assert.isNull(body, 'The callout exception should be muted.');
    }

    @IsTest
    static void mutedFailureReturnsEmptyResponse() {
        // Setup
        Callout.mock(TrackEventEndpoint.class).statusCodeInternalServerError().body('{"message":"Server Error"}');

        // Test
        Callout.Response response = Callout.send(new TrackEventEndpoint());

        // Verify
        Assert.isNotNull(response, 'A muted failure should return a response, so its methods can be called.');
        Assert.isNull(response.body(), 'The body of a muted failure should be null.');
        Assert.isNull(response.bodyAsMap(), 'The body map of a muted failure should be null.');
        Assert.isNull(response.bodyAsBlob(), 'The body blob of a muted failure should be null.');
        Assert.isNull(response.httpResponse(), 'A muted failure should have no raw response.');
    }

    @IsTest
    static void mutedErrorResponseIsLogged() {
        // Setup
        TestLogger logger = new TestLogger();
        Callout.loggerLoader.logger = logger;
        Callout.mock(TrackEventEndpoint.class).statusCodeInternalServerError();

        // Test
        Callout.send(new TrackEventEndpoint());

        // Verify
        Assert.areEqual(1, logger.results.size(), 'The muted error response should still be logged.');
    }

    @IsTest
    static void mutedEndpointReturnsSuccessBody() {
        // Setup
        Callout.mock(TrackEventEndpoint.class).statusCodeAccepted().body('{"jobId":"J-1"}');

        // Test
        Job job = (Job) Callout.send(new TrackEventEndpoint()).body();

        // Verify
        Assert.areEqual('J-1', job?.jobId, 'A successful response of a muted endpoint should be returned.');
    }

    @IsTest
    static void organizationIsQueriedOncePerTransaction() {
        // Setup
        Callout.mock(GetPostEndpoint.class);
        Callout.send(new GetPostEndpoint(), 1);
        Integer queriesAfterFirstCallout = Limits.getQueries();

        // Test
        Callout.send(new GetPostEndpoint(), 2);

        // Verify
        Assert.areEqual(queriesAfterFirstCallout, Limits.getQueries(), 'The organization should be queried only once per transaction.');
    }

    @IsTest
    static void loggerIsQueriedOncePerTransaction() {
        // Setup
        Callout.mock(GetCommentsEndpoint.class);
        Callout.send(new GetCommentsEndpoint());
        Integer queriesAfterFirstCallout = Limits.getQueries();

        // Test
        Callout.send(new GetCommentsEndpoint());

        // Verify
        Assert.areEqual(queriesAfterFirstCallout, Limits.getQueries(), 'The logger should be queried only once per transaction, also when the org has no logger.');
    }

    @IsTest
    static void orgMockDoesNotAnswerInTests() {
        // Setup
        Callout.mock(GetPostEndpoint.class).body('{"id":1,"title":"HTTP mock"}');

        // Test
        Post post = (Post) Callout.send(new GetPostEndpoint(), 1).body();

        // Verify
        Assert.areEqual('HTTP mock', post.title, 'The HTTP mock should answer, because org mocks never answer in Apex tests.');
    }

    @IsTest
    static void orgMockChaining() {
        // Setup
        Callout.OrgMock orgMock = Callout.OrgMock('Found');

        // Test
        Callout.OrgMock chainedOrgMock = orgMock.statusCode(202)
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
            return Callout.NamedCredential('TestApi').description('Test API').errorResponseType(ApiError.class);
        }
    }

    public class AuditedApi implements Callout.Api {
        public Callout.ApiConfig config() {
            return Callout.NamedCredential('TestApi').logAll();
        }
    }

    public class MutedApi implements Callout.Api {
        public Callout.ApiConfig config() {
            return Callout.NamedCredential('TestApi').muteExceptions();
        }
    }

    public class ReportsApi implements Callout.Api {
        public Callout.ApiConfig config() {
            return Callout.NamedCredential('TestApi').logErrors();
        }
    }

    public class HealthApi implements Callout.Api {
        public Callout.ApiConfig config() {
            return Callout.NamedCredential('TestApi').logNothing();
        }
    }

    public class ProfileApi implements Callout.Api {
        public Callout.ApiConfig config() {
            return Callout.NamedCredential('TestApi').timeout(5000).header('Accept', 'application/json').header('X-Client-Id', 'client-42');
        }
    }

    public class GetProfileEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/profile');
        }

        public Callout.Api api() {
            return new ProfileApi();
        }
    }

    public class GetXmlProfileEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/profile.xml').header('Accept', 'application/xml');
        }

        public Callout.Api api() {
            return new ProfileApi();
        }
    }

    public class RatesApi implements Callout.Api {
        public Callout.ApiConfig config() {
            return Callout.NamedCredential('TestApi').query('version', 2).query('format', 'json');
        }
    }

    public class GetRatesEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/rates');
        }

        public Callout.Api api() {
            return new RatesApi();
        }
    }

    public class ExportRatesEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/rates/export');
        }

        public Callout.Api api() {
            return new RatesApi();
        }

        public Callout.Params params(Object format) {
            return Callout.Params().query('format', format);
        }
    }

    public class PaymentsApi implements Callout.Api {
        public Callout.ApiConfig config() {
            return Callout.NamedCredential('TestApi').clientCertificateName('PaymentsCertificate');
        }
    }

    public class GetPaymentsEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/payments');
        }

        public Callout.Api api() {
            return new PaymentsApi();
        }
    }

    public class GetPayoutsEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/payouts').clientCertificateName('PayoutsCertificate');
        }

        public Callout.Api api() {
            return new PaymentsApi();
        }
    }

    public class GatewayApi implements Callout.Api {
        public Callout.ApiConfig config() {
            return Callout.NamedCredential('TestApi').errorResponseType(ApiError.class).responseTypeForCode(202, Job.class).responseTypeForCode(429, RateLimit.class);
        }
    }

    public class CreateImportEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.PostOn('/imports').successResponseType(Post.class).errorResponseType(ValidationError.class);
        }

        public Callout.Api api() {
            return new GatewayApi();
        }
    }

    public class CreateExportEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.PostOn('/exports').responseTypeForCode(429, ExportLimit.class);
        }

        public Callout.Api api() {
            return new GatewayApi();
        }
    }

    public class GetAuditEntriesEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/audit-entries');
        }

        public Callout.Api api() {
            return new AuditedApi();
        }
    }

    public class GetAuditSummaryEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/audit-summary').logErrors();
        }

        public Callout.Api api() {
            return new AuditedApi();
        }
    }

    public class GetStatsEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/stats');
        }

        public Callout.Api api() {
            return new MutedApi();
        }
    }

    public class GetReportEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/report');
        }

        public Callout.Api api() {
            return new ReportsApi();
        }
    }

    public class GetHealthEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/health');
        }

        public Callout.Api api() {
            return new HealthApi();
        }
    }

    public class GetCommentsEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/comments').logAll();
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class LoginEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.PostOn('/auth/login').logNothing();
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class TrackEventEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.PostOn('/events').successResponseType(Job.class).muteExceptions();
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class TestLogger implements Callout.Logger {
        public List<Callout.Result> results = new List<Callout.Result>();

        public void log(Callout.Result result) {
            this.results.add(result);
        }
    }

    public class GetPostEndpoint implements Callout.Endpoint, Callout.Parameterized, Callout.OrgMockable {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/posts/{postId}').description('Get Post').timeout(20000).header('Content-Type', 'application/json').successResponseType(Post.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object postId) {
            return Callout.Params().path('postId', postId);
        }

        public List<Callout.OrgMock> orgMocks() {
            return new List<Callout.OrgMock>{ Callout.OrgMock('Found').statusCodeOk().body('{"id":1,"title":"Org mock"}').asDefault() };
        }
    }

    public class GetPostCommentsEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/posts/{postId}/comments');
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class GetPostsEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/posts').successResponseType(List<Post>.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class SearchPostsEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/posts').header('Accept', 'application/json').successResponseType(List<Post>.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object input) {
            SearchRequest request = (SearchRequest) input;
            return Callout.Params()
                .query('search', request.keyword)
                .query('author', request.author)
                .query('page', request.page)
                .header('X-Request-Id', request.requestId)
                .header('Accept', request.accept);
        }
    }

    public class CreatePostEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.PostOn('/posts')
                .header('Content-Type', 'application/json')
                .requestType(Post.class)
                .successResponseType(Post.class)
                .errorResponseType(ValidationError.class)
                .responseTypeForCode(202, Job.class)
                .responseTypeForCode(409, DuplicatePost.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class UpdatePostEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.PutOn('/posts/{postId}').requestType(Post.class).successResponseType(Post.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object input) {
            Post post = (Post) input;
            return Callout.Params().path('postId', post.id).body(post);
        }
    }

    public class PatchPostEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.PatchOn('/posts/{postId}').requestType(Post.class).successResponseType(Post.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object input) {
            Post post = (Post) input;
            return Callout.Params().path('postId', post.id).body(post);
        }
    }

    public class DeletePostEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.DeleteOn('/posts/{postId}').successResponseType(Post.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object postId) {
            return Callout.Params().path('postId', postId);
        }
    }

    public class SecuredEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/secured').clientCertificateName('TestCertificate').successResponseType(Post.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class UploadFileEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.PostOn('/files').compressed();
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object file) {
            return Callout.Params().bodyAsBlob((Blob) file);
        }
    }

    public class RequestTokenEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.PostOn('/oauth/token').header('Content-Type', 'application/x-www-form-urlencoded');
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object form) {
            return Callout.Params().bodyAsForm((Map<String, Object>) form);
        }
    }

    public class DownloadFileEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/files/report.pdf');
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class CreateXmlPostEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.PostOn('/xml/posts').header('Content-Type', 'application/xml').successResponseType(Post.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object document) {
            return Callout.Params().bodyDocument((Dom.Document) document);
        }
    }

    public class TrackPostViewEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.PostOn('/posts/{postId}/views').muteExceptions();
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object postId) {
            return Callout.Params().path('postId', postId);
        }
    }

    public class GetAuthorEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/authors/{authorId}');
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object input) {
            AuthorRequest request = (AuthorRequest) input;
            return Callout.Params().path('authorId', request.authorId).path('postId', request.postId);
        }
    }

    public class GetCategoriesEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('categories');
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class GetDraftsEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return null;
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class GetPublishedPostsEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/posts?status=published').successResponseType(List<Post>.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object keyword) {
            return Callout.Params().query('search', keyword);
        }
    }

    public class GetTopPostsEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/posts/top').successResponseType(List<Post>.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object minScore) {
            return Callout.Params().query('minScore', minScore);
        }
    }

    public class GetFeedEndpoint implements Callout.Endpoint, Callout.Parameterized {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/feed');
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Callout.Params params(Object input) {
            return null;
        }
    }

    public class GetSettingsEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/settings').successResponseType(Map<String, Object>.class).errorResponseType(Map<String, Object>.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class GetTagsEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/tags').successResponseType(List<Object>.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class PingEndpoint implements Callout.Endpoint {
        public Callout.EndpointConfig config() {
            return Callout.GetOn('/ping').successResponseType(Object.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class AuthorRequest {
        public String authorId;
        public String postId;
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

    public class ApiError {
        public String message;
    }

    public class ValidationError {
        public List<String> errors;
    }

    public class DuplicatePost {
        public Integer existingPostId;
    }

    public class Job {
        public String jobId;
    }

    public class RateLimit {
        public Integer retryAfter;
    }

    public class ExportLimit {
        public Integer maxExports;
    }
}
