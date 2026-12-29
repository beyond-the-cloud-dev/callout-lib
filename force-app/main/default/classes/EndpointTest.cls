/**
 * @description Tests for the Endpoint class.
 * Copyright (c) 2027 Beyond The Cloud Sp. z o.o. (BeyondTheCloud.Dev)
 * Licensed under the MIT License (https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/LICENSE)
 *
 * v0.3.0
 *
 * PMD False Positives:
 * - ApexDoc: Test endpoints and APIs are self-documented.
 * - CyclomaticComplexity: It is a library and we tried to put everything into ONE test class
 * - ApexUnitTestClassShouldHaveRunAs: Callouts do not depend on the running user
 **/
@SuppressWarnings('PMD.ApexDoc,PMD.CyclomaticComplexity,PMD.ApexUnitTestClassShouldHaveRunAs')
@IsTest(IsParallel=true)
private class EndpointTest {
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
    static void pathWithTwoPlaceholders() {
        // Setup
        Callout.mock(GetAuthorPostEndpoint.class);

        AuthorRequest request = new AuthorRequest();
        request.authorId = '7';
        request.postId = '1';

        // Test
        Callout.send(new GetAuthorPostEndpoint(), request);

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/authors/7/posts/1').get(), 'Every placeholder should be replaced with its own value.');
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
    static void emptyPath() {
        // Setup
        Callout.mock(NotifySubscribersEndpoint.class);

        // Test
        Callout.send(new NotifySubscribersEndpoint());

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi').post(), 'An empty path should add nothing to the URL of the Named Credential.');
    }

    @IsTest
    static void emptyPathWithQueryParam() {
        // Setup
        Callout.mock(GetArchiveEndpoint.class);

        // Test
        Callout.send(new GetArchiveEndpoint(), 2);

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi?page=2').get(), 'The query string should follow the Named Credential directly.');
    }

    @IsTest
    static void pathWithOnlyASlash() {
        // Setup
        Callout.mock(PublishPostsEndpoint.class);

        // Test
        Callout.send(new PublishPostsEndpoint());

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/').post(), 'A path with only a slash should be sent.');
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
    static void queryParamNameIsUrlEncoded() {
        // Setup
        Callout.mock(FilterPostsEndpoint.class).body('[]');

        // Test
        Callout.send(new FilterPostsEndpoint());

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/posts?filter%5Bstatus%5D=published').get(), 'The name of the query param should be URL encoded.');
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
    static void queryParamWithSameNameIsReplaced() {
        // Setup
        Callout.mock(FilterPostsEndpoint.class).body('[]');

        // Test
        Callout.send(new FilterPostsEndpoint(), 'draft');

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/posts?filter%5Bstatus%5D=draft').get(), 'A second query param with the same name should replace the first one.');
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
    static void queryParamDateIsSentInIsoFormat() {
        // Setup
        Callout.mock(GetChangesEndpoint.class);

        // Test
        Callout.send(new GetChangesEndpoint(), Date.newInstance(2026, 12, 17));

        // Verify
        Assert.areEqual(1, HttpMock.requestsTo('callout:TestApi/changes?since=2026-12-17').get(), 'A date in the query should be sent as yyyy-MM-dd.');
    }

    @IsTest
    static void queryParamDatetimeIsSentInGmt() {
        // Setup
        Callout.mock(GetChangesEndpoint.class);

        Datetime since = Datetime.newInstanceGmt(Date.newInstance(2025, 12, 31), Time.newInstance(22, 5, 7, 123));

        // Test
        Callout.send(new GetChangesEndpoint(), since);

        // Verify
        Assert.areEqual(
            1,
            HttpMock.requestsTo('callout:TestApi/changes?since=2025-12-31T22%3A05%3A07.123Z').get(),
            'A datetime in the query should be sent in GMT, with milliseconds and a Z at the end.'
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
        Assert.isTrue(String.isBlank(HttpMock.requestsTo('callout:TestApi/feed').lastGet().getBody()), 'The input should not be sent as the body when params() returns null.');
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
    static void paramsHeaderOverridesEndpointHeaderInAnotherCase() {
        // Setup
        Callout.mock(DownloadPostsEndpoint.class);

        // Test
        Callout.send(new DownloadPostsEndpoint(), 'text/csv');

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/posts/download').lastGet();
        Assert.areEqual('text/csv', request.getHeader('accept'), 'The params header should be set on the request.');
        Assert.areNotEqual('application/json', request.getHeader('Accept'), 'The endpoint header should be replaced, although its name is written in another case.');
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
    static void paramsBody() {
        // Setup
        Callout.mock(UpdatePostEndpoint.class);

        Post post = new Post();
        post.id = 1;
        post.title = 'Updated';

        // Test
        Callout.send(new UpdatePostEndpoint(), post);

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/posts/1').lastPut();
        Assert.areEqual(JSON.serialize(post), request.getBody(), 'The body from the params should be serialized to JSON and sent.');
    }

    @IsTest
    static void paramsWithoutBody() {
        // Setup
        Callout.mock(GetPostEndpoint.class);

        // Test
        Callout.send(new GetPostEndpoint(), 1);

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/posts/1').lastGet();
        Assert.isTrue(String.isBlank(request.getBody()), 'The input should not be sent as the body when params() sets no body.');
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
    static void bodyAsFormDateIsSentInIsoFormat() {
        // Setup
        Callout.mock(RequestTokenEndpoint.class);

        // Test
        Callout.send(new RequestTokenEndpoint(), new Map<String, Object>{ 'valid_on' => Date.newInstance(2026, 12, 17) });

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/oauth/token').lastPost();
        Assert.areEqual('valid_on=2026-12-17', request.getBody(), 'A date in the form should be sent as yyyy-MM-dd.');
    }

    @IsTest
    static void bodyAsFormDatetimeIsSentInGmt() {
        // Setup
        Callout.mock(RequestTokenEndpoint.class);

        Datetime validUntil = Datetime.newInstanceGmt(Date.newInstance(2025, 12, 31), Time.newInstance(22, 5, 7, 123));

        // Test
        Callout.send(new RequestTokenEndpoint(), new Map<String, Object>{ 'valid_until' => validUntil });

        // Verify
        HttpRequest request = HttpMock.requestsTo('callout:TestApi/oauth/token').lastPost();
        Assert.areEqual('valid_until=2025-12-31T22%3A05%3A07.123Z', request.getBody(), 'A datetime in the form should be sent in GMT, with milliseconds and a Z at the end.');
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
    static void timeout() {
        // Setup
        Callout.mock(ExportPostsEndpoint.class);

        Exception timeoutException = null;

        // Test
        try {
            Callout.send(new ExportPostsEndpoint());
        } catch (CalloutException e) {
            timeoutException = e;
        }

        // Verify
        Assert.isNotNull(timeoutException, 'The exception should be thrown, because Salesforce does not accept a timeout of 0.');
        Assert.isTrue(timeoutException.getMessage().startsWith('Timeout must be'), 'The timeout from the endpoint config should be set on the request.');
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
    static void successResponseTypeForEverySuccessCode() {
        // Setup
        Callout.mock(GetPostEndpoint.class).statusCode(200).body('{"id":1}');
        Callout.mock(GetPostEndpoint.class).statusCode(299).body('{"id":2}');

        // Test
        Object firstBody = Callout.send(new GetPostEndpoint(), 1).body();
        Object secondBody = Callout.send(new GetPostEndpoint(), 2).body();

        // Verify
        Assert.isInstanceOfType(firstBody, Post.class, 'The status code 200 should get the success response type.');
        Assert.isInstanceOfType(secondBody, Post.class, 'The status code 299 should get the success response type.');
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
    static void withoutSuccessResponseType() {
        // Setup
        Callout.mock(UploadFileEndpoint.class).body('{"id":1}');

        // Test
        Object body = Callout.send(new UploadFileEndpoint(), Blob.valueOf('File content')).body();

        // Verify
        Assert.isNull(body, 'The body should be null when the endpoint has no success response type.');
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
    static void errorResponseTypeForEveryErrorCode() {
        // Setup
        List<Integer> statusCodes = new List<Integer>{ 300, 399, 400, 499, 500, 599 };

        for (Integer statusCode : statusCodes) {
            Callout.mock(GetSettingsEndpoint.class).statusCode(statusCode).body('{"code":"E42"}');
        }

        Map<Integer, Object> errorByStatusCode = new Map<Integer, Object>();

        // Test
        for (Integer i = 0; i < statusCodes.size(); i++) {
            try {
                Callout.send(new GetSettingsEndpoint());
            } catch (Callout.ErrorResponseException e) {
                errorByStatusCode.put(e.statusCode(), e.error());
            }
        }

        // Verify
        for (Integer statusCode : statusCodes) {
            Assert.isInstanceOfType(errorByStatusCode.get(statusCode), Map<String, Object>.class, 'The status code ' + statusCode + ' should get the error response type.');
        }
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
    static void successCode() {
        // Setup
        Callout.mock(FindPostEndpoint.class).statusCodeNotFound().body('{"title":"Untitled"}');

        // Test
        Callout.Response response = Callout.send(new FindPostEndpoint());

        // Verify
        Assert.areEqual(404, response.httpResponse().getStatusCode(), 'The success code should be returned instead of thrown.');
        Assert.isInstanceOfType(response.body(), ApiError.class, 'The body should keep the response type of its status code.');
    }

    @IsTest
    static void successCodes() {
        // Setup
        Callout.mock(FindPostEndpoint.class).statusCode(302);
        Callout.mock(FindPostEndpoint.class).statusCode(410);

        // Test
        Integer firstStatusCode = Callout.send(new FindPostEndpoint()).httpResponse().getStatusCode();
        Integer secondStatusCode = Callout.send(new FindPostEndpoint()).httpResponse().getStatusCode();

        // Verify
        Assert.areEqual(302, firstStatusCode, 'The first success code should be returned instead of thrown.');
        Assert.areEqual(410, secondStatusCode, 'The second success code should be returned instead of thrown.');
    }

    @IsTest
    static void responseTypeForCodeOfSuccessCode() {
        // Setup
        Callout.mock(FindPostEndpoint.class).statusCode(410).body('{"errors":["Deleted by the author."]}');

        // Test
        Object body = Callout.send(new FindPostEndpoint()).body();

        // Verify
        Assert.isInstanceOfType(body, ValidationError.class, 'The response type for the status code should replace the error response type.');
    }

    @IsTest
    static void responseTypeForCodeWinsInAnyOrder() {
        // Setup
        Callout.mock(MergePostsEndpoint.class).statusCode(409).body('{"existingPostId":7}');

        Callout.ErrorResponseException errorResponse = null;

        // Test
        try {
            Callout.send(new MergePostsEndpoint());
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.isInstanceOfType(errorResponse?.error(), DuplicatePost.class, 'The response type for the status code should win, also when errorResponseType() is called after it.');
    }

    @IsTest
    static void statusCodeAbove599HasNoResponseType() {
        // Setup
        Callout.mock(GetPostEndpoint.class).statusCode(999).body('{"message":"Failed"}');

        Callout.ErrorResponseException errorResponse = null;

        // Test
        try {
            Callout.send(new GetPostEndpoint(), 1);
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.areEqual(999, errorResponse?.statusCode(), 'A status code above 599 should be thrown.');
        Assert.isNull(errorResponse.error(), 'A status code above 599 should have no response type.');
    }

    @IsTest
    static void errorCode() {
        // Setup
        Callout.mock(GetSubscriptionEndpoint.class).statusCode(206).body('{"errors":["Subscription is incomplete."]}');

        Callout.ErrorResponseException errorResponse = null;

        // Test
        try {
            Callout.send(new GetSubscriptionEndpoint());
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.areEqual(206, errorResponse?.statusCode(), 'The error code should be thrown.');
        Assert.isInstanceOfType(errorResponse.error(), ValidationError.class, 'The body should be deserialized into the response type for the status code.');
    }

    @IsTest
    static void errorCodes() {
        // Setup
        Callout.mock(GetSubscriptionEndpoint.class).statusCode(203);
        Callout.mock(GetSubscriptionEndpoint.class).statusCode(207);

        List<Integer> statusCodes = new List<Integer>();

        // Test
        for (Integer i = 0; i < 2; i++) {
            try {
                Callout.send(new GetSubscriptionEndpoint());
            } catch (Callout.ErrorResponseException e) {
                statusCodes.add(e.statusCode());
            }
        }

        // Verify
        Assert.areEqual(new List<Integer>{ 203, 207 }, statusCodes, 'Each error code should be thrown.');
    }

    @IsTest
    static void lastCallForStatusCodeWins() {
        // Setup
        Callout.mock(GetRevisionEndpoint.class).statusCode(206);
        Callout.mock(GetRevisionEndpoint.class).statusCodeNotFound();

        Callout.ErrorResponseException errorResponse = null;

        // Test
        Callout.Response response = Callout.send(new GetRevisionEndpoint());

        try {
            Callout.send(new GetRevisionEndpoint());
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.areEqual(206, response.httpResponse().getStatusCode(), 'successCode() after errorCode() should make the status code a success.');
        Assert.areEqual(404, errorResponse?.statusCode(), 'errorCode() after successCode() should make the status code an error.');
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
    static void endpointLogErrors() {
        // Setup
        TestLogger logger = new TestLogger();
        Callout.loggerLoader.logger = logger;
        Callout.mock(GetIncidentsEndpoint.class).statusCodeOk();
        Callout.mock(GetIncidentsEndpoint.class).statusCodeInternalServerError();

        Exception errorResponse = null;

        // Test
        Callout.send(new GetIncidentsEndpoint());

        try {
            Callout.send(new GetIncidentsEndpoint());
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.isNotNull(errorResponse, 'The error response should be thrown.');
        Assert.areEqual(1, logger.results.size(), 'Only the error response should be logged, because the endpoint logs errors.');
        Assert.areEqual(500, logger.results[0].response().getStatusCode(), 'The logged result should hold the error response.');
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
    static void successCodeIsNotLoggedByDefault() {
        // Setup
        TestLogger logger = new TestLogger();
        Callout.loggerLoader.logger = logger;
        Callout.mock(FindPostEndpoint.class).statusCodeNotFound();

        // Test
        Callout.send(new FindPostEndpoint());

        // Verify
        Assert.areEqual(0, logger.results.size(), 'A success code should not be logged by default.');
    }

    @IsTest
    static void errorCodeIsLoggedByDefault() {
        // Setup
        TestLogger logger = new TestLogger();
        Callout.loggerLoader.logger = logger;
        Callout.mock(GetSubscriptionEndpoint.class).statusCode(206);

        Exception errorResponse = null;

        // Test
        try {
            Callout.send(new GetSubscriptionEndpoint());
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.isNotNull(errorResponse, 'The error code should be thrown.');
        Assert.areEqual(1, logger.results.size(), 'An error code should be logged by default.');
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
    static void orgMockDoesNotAnswerInTests() {
        // Setup
        Callout.mock(GetPostEndpoint.class).body('{"id":1,"title":"HTTP mock"}');

        // Test
        Post post = (Post) Callout.send(new GetPostEndpoint(), 1).body();

        // Verify
        Assert.areEqual('HTTP mock', post.title, 'The HTTP mock should answer, because org mocks never answer in Apex tests.');
    }

    @IsTest
    static void endpointMockInSandboxes() {
        // Test
        Endpoint.CalloutEndpointConfig config = (Endpoint.CalloutEndpointConfig) Endpoint.GetOn('/stock');
        Endpoint.CalloutEndpointConfig mockedConfig = (Endpoint.CalloutEndpointConfig) Endpoint.GetOn('/stock').mockInSandboxes();

        // Verify
        Assert.isFalse(config.isMockedInSandboxes, 'Sandboxes should make the real callout unless the endpoint turns org mocks on.');
        Assert.isTrue(mockedConfig.isMockedInSandboxes, 'mockInSandboxes() should turn org mocks on in sandboxes.');
    }

    @IsTest
    static void endpointMockInSandboxesDoesNotAnswerInTests() {
        // Setup
        Callout.mock(GetStockEndpoint.class).body('{"id":1,"title":"HTTP mock"}');

        // Test
        Post post = (Post) Callout.send(new GetStockEndpoint()).body();

        // Verify
        Assert.areEqual('HTTP mock', post.title, 'The HTTP mock should answer, because org mocks never answer in Apex tests.');
    }

    @IsTest
    static void orgMockStatusCodes() {
        // Test
        HttpResponse defaultResponse = ((Endpoint.OrgMockResponse) Endpoint.OrgMock('Default')).respond();
        HttpResponse acceptedResponse = ((Endpoint.OrgMockResponse) Endpoint.OrgMock('Accepted').statusCode(202)).respond();
        HttpResponse okResponse = ((Endpoint.OrgMockResponse) Endpoint.OrgMock('Ok').statusCode(202).statusCodeOk()).respond();
        HttpResponse createdResponse = ((Endpoint.OrgMockResponse) Endpoint.OrgMock('Created').statusCodeCreated()).respond();
        HttpResponse notFoundResponse = ((Endpoint.OrgMockResponse) Endpoint.OrgMock('Not found').statusCodeNotFound()).respond();
        HttpResponse serverErrorResponse = ((Endpoint.OrgMockResponse) Endpoint.OrgMock('Down').statusCodeInternalServerError()).respond();

        // Verify
        Assert.areEqual(200, defaultResponse.getStatusCode(), 'An org mock should answer with 200 when no status code is set.');
        Assert.areEqual(202, acceptedResponse.getStatusCode(), 'statusCode() should set the given status code.');
        Assert.areEqual(200, okResponse.getStatusCode(), 'statusCodeOk() should set 200.');
        Assert.areEqual(201, createdResponse.getStatusCode(), 'statusCodeCreated() should set 201.');
        Assert.areEqual(404, notFoundResponse.getStatusCode(), 'statusCodeNotFound() should set 404.');
        Assert.areEqual(500, serverErrorResponse.getStatusCode(), 'statusCodeInternalServerError() should set 500.');
    }

    @IsTest
    static void orgMockBody() {
        // Setup
        Post post = new Post();
        post.id = 1;
        post.title = 'Org mock';

        // Test
        HttpResponse response = ((Endpoint.OrgMockResponse) Endpoint.OrgMock('Found').body(post)).respond();

        // Verify
        Assert.areEqual(JSON.serialize(post), response.getBody(), 'An object should be serialized to JSON and returned as the body.');
    }

    @IsTest
    static void orgMockBodyAsString() {
        // Setup
        String body = '{"id":1,"title":"Org mock"}';

        // Test
        HttpResponse response = ((Endpoint.OrgMockResponse) Endpoint.OrgMock('Found').body(body)).respond();

        // Verify
        Assert.areEqual(body, response.getBody(), 'A String should be returned as the body without serialization.');
    }

    @IsTest
    static void orgMockHeader() {
        // Test
        HttpResponse response = ((Endpoint.OrgMockResponse) Endpoint.OrgMock('Created').header('Location', '/posts/7')).respond();

        // Verify
        Assert.areEqual('/posts/7', response.getHeader('Location'), 'The header should be set on the response.');
    }

    @IsTest
    static void orgMockThrowsException() {
        // Setup
        Endpoint.OrgMockResponse orgMock = (Endpoint.OrgMockResponse) Endpoint.OrgMock('Timeout').throwsException(new CalloutException('Read timed out'));

        Exception calloutException = null;

        // Test
        try {
            orgMock.respond();
        } catch (CalloutException e) {
            calloutException = e;
        }

        // Verify
        Assert.areEqual('Read timed out', calloutException?.getMessage(), 'The org mock should throw the given exception instead of returning a response.');
    }

    @IsTest
    static void orgMockAsDefault() {
        // Test
        Endpoint.OrgMockResponse orgMock = (Endpoint.OrgMockResponse) Endpoint.OrgMock('Found');
        Endpoint.OrgMockResponse defaultOrgMock = (Endpoint.OrgMockResponse) Endpoint.OrgMock('Found').asDefault();

        // Verify
        Assert.isFalse(orgMock.isDefault, 'An org mock should not be the default unless it is marked as such.');
        Assert.isTrue(defaultOrgMock.isDefault, 'asDefault() should make the org mock the default.');
    }

    @IsTest
    static void orgMockChaining() {
        // Setup
        Endpoint.OrgMock orgMock = Endpoint.OrgMock('Found');

        // Test
        Endpoint.OrgMock chainedOrgMock = orgMock.statusCode(202)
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

    public class HealthApi implements Callout.Api {
        public Callout.ApiConfig config() {
            return Callout.NamedCredential('TestApi').logNothing();
        }
    }

    public class GetCommentsEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/comments').logAll();
        }
    }

    public class LoginEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.PostOn('/auth/login').logNothing();
        }
    }

    public class GetIncidentsEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new HealthApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/incidents').logErrors();
        }
    }

    public class TrackEventEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.PostOn('/events').successResponseType(Job.class).muteExceptions();
        }
    }

    public class GetStockEndpoint implements Endpoint.Definition, Endpoint.OrgMockable {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/stock').successResponseType(Post.class).mockInSandboxes();
        }

        public List<Endpoint.OrgMock> orgMocks() {
            return new List<Endpoint.OrgMock>{ Endpoint.OrgMock('Found').body('{"id":1,"title":"Org mock"}').asDefault() };
        }
    }

    public class TestLogger implements Callout.Logger {
        public List<Callout.Result> results = new List<Callout.Result>();

        public void log(Callout.Result result) {
            this.results.add(result);
        }
    }

    public class GetPostEndpoint implements Endpoint.Definition, Endpoint.Parameterized, Endpoint.OrgMockable {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/posts/{postId}').description('Get Post').timeout(20000).header('Content-Type', 'application/json').successResponseType(Post.class);
        }

        public Endpoint.Params params(Object postId) {
            return Endpoint.Params().path('postId', postId);
        }

        public List<Endpoint.OrgMock> orgMocks() {
            return new List<Endpoint.OrgMock>{ Endpoint.OrgMock('Found').statusCodeOk().body('{"id":1,"title":"Org mock"}').asDefault() };
        }
    }

    public class GetPostCommentsEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/posts/{postId}/comments');
        }
    }

    public class GetPostsEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/posts').successResponseType(List<Post>.class);
        }
    }

    public class SearchPostsEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/posts').header('Accept', 'application/json').successResponseType(List<Post>.class);
        }

        public Endpoint.Params params(Object input) {
            SearchRequest request = (SearchRequest) input;
            return Endpoint.Params()
                .query('search', request.keyword)
                .query('author', request.author)
                .query('page', request.page)
                .header('X-Request-Id', request.requestId)
                .header('Accept', request.accept);
        }
    }

    public class FilterPostsEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/posts').successResponseType(List<Post>.class);
        }

        public Endpoint.Params params(Object status) {
            return Endpoint.Params().query('filter[status]', 'published').query('filter[status]', status);
        }
    }

    public class DownloadPostsEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/posts/download').header('Accept', 'application/json');
        }

        public Endpoint.Params params(Object format) {
            return Endpoint.Params().header('accept', (String) format);
        }
    }

    public class ExportPostsEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/posts/export').timeout(0);
        }
    }

    public class CreatePostEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.PostOn('/posts')
                .header('Content-Type', 'application/json')
                .requestType(Post.class)
                .successResponseType(Post.class)
                .errorResponseType(ValidationError.class)
                .responseTypeForCode(202, Job.class)
                .responseTypeForCode(409, DuplicatePost.class);
        }
    }

    public class FindPostEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/posts/latest')
                .successResponseType(Post.class)
                .responseTypeForCode(410, ValidationError.class)
                .successCode(404)
                .successCodes(new Set<Integer>{ 302, 410 });
        }
    }

    public class MergePostsEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.PostOn('/posts/merge').responseTypeForCode(409, DuplicatePost.class).errorResponseType(ValidationError.class);
        }
    }

    public class GetSubscriptionEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/subscription')
                .successResponseType(Post.class)
                .responseTypeForCode(206, ValidationError.class)
                .errorCode(206)
                .errorCodes(new Set<Integer>{ 203, 207 });
        }
    }

    public class GetRevisionEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/revision').errorCode(206).successCode(206).successCode(404).errorCode(404);
        }
    }

    public class UpdatePostEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.PutOn('/posts/{postId}').requestType(Post.class).successResponseType(Post.class);
        }

        public Endpoint.Params params(Object input) {
            Post post = (Post) input;
            return Endpoint.Params().path('postId', post.id).body(post);
        }
    }

    public class PatchPostEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.PatchOn('/posts/{postId}').requestType(Post.class).successResponseType(Post.class);
        }

        public Endpoint.Params params(Object input) {
            Post post = (Post) input;
            return Endpoint.Params().path('postId', post.id).body(post);
        }
    }

    public class DeletePostEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.DeleteOn('/posts/{postId}').successResponseType(Post.class);
        }

        public Endpoint.Params params(Object postId) {
            return Endpoint.Params().path('postId', postId);
        }
    }

    public class SecuredEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/secured').clientCertificateName('TestCertificate').successResponseType(Post.class);
        }
    }

    public class UploadFileEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.PostOn('/files').compressed();
        }

        public Endpoint.Params params(Object file) {
            return Endpoint.Params().bodyAsBlob((Blob) file);
        }
    }

    public class RequestTokenEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.PostOn('/oauth/token').header('Content-Type', 'application/x-www-form-urlencoded');
        }

        public Endpoint.Params params(Object form) {
            return Endpoint.Params().bodyAsForm((Map<String, Object>) form);
        }
    }

    public class CreateXmlPostEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.PostOn('/xml/posts').header('Content-Type', 'application/xml').successResponseType(Post.class);
        }

        public Endpoint.Params params(Object document) {
            return Endpoint.Params().bodyDocument((Dom.Document) document);
        }
    }

    public class TrackPostViewEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.PostOn('/posts/{postId}/views').muteExceptions();
        }

        public Endpoint.Params params(Object postId) {
            return Endpoint.Params().path('postId', postId);
        }
    }

    public class GetAuthorEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/authors/{authorId}');
        }

        public Endpoint.Params params(Object input) {
            AuthorRequest request = (AuthorRequest) input;
            return Endpoint.Params().path('authorId', request.authorId).path('postId', request.postId);
        }
    }

    public class GetAuthorPostEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/authors/{authorId}/posts/{postId}');
        }

        public Endpoint.Params params(Object input) {
            AuthorRequest request = (AuthorRequest) input;
            return Endpoint.Params().path('authorId', request.authorId).path('postId', request.postId);
        }
    }

    public class GetCategoriesEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('categories');
        }
    }

    public class NotifySubscribersEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.PostOn('');
        }
    }

    public class GetArchiveEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('');
        }

        public Endpoint.Params params(Object page) {
            return Endpoint.Params().query('page', page);
        }
    }

    public class PublishPostsEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.PostOn('/');
        }
    }

    public class GetDraftsEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return null;
        }
    }

    public class GetPublishedPostsEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/posts?status=published').successResponseType(List<Post>.class);
        }

        public Endpoint.Params params(Object keyword) {
            return Endpoint.Params().query('search', keyword);
        }
    }

    public class GetTopPostsEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/posts/top').successResponseType(List<Post>.class);
        }

        public Endpoint.Params params(Object minScore) {
            return Endpoint.Params().query('minScore', minScore);
        }
    }

    public class GetChangesEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/changes');
        }

        public Endpoint.Params params(Object since) {
            return Endpoint.Params().query('since', since);
        }
    }

    public class GetFeedEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/feed');
        }

        public Endpoint.Params params(Object input) {
            return null;
        }
    }

    public class GetSettingsEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/settings').successResponseType(Map<String, Object>.class).errorResponseType(Map<String, Object>.class);
        }
    }

    public class GetTagsEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/tags').successResponseType(List<Object>.class);
        }
    }

    public class PingEndpoint implements Endpoint.Definition {
        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Config config() {
            return Endpoint.GetOn('/ping').successResponseType(Object.class);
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
}
