/**
 * @description Tests for the Callout class.
 * Copyright (c) 2027 Beyond The Cloud Sp. z o.o. (BeyondTheCloud.Dev)
 * Licensed under the MIT License (https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/LICENSE)
 *
 * v0.3.0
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
    static void emptyResponseBody() {
        // Setup
        Callout.mock(DeletePostEndpoint.class).statusCodeNoContent().body('');

        // Test
        Object body = Callout.send(new DeletePostEndpoint(), 1).body();

        // Verify
        Assert.isNull(body, 'An empty response body should be returned as null.');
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
    static void redirectResponseThrows() {
        // Setup
        Callout.mock(GetPostEndpoint.class).statusCode(302).header('Location', '/posts/2');

        Callout.ErrorResponseException errorResponse = null;

        // Test
        try {
            Callout.send(new GetPostEndpoint(), 1);
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.areEqual(302, errorResponse?.statusCode(), 'A redirect should be thrown as an error, because Salesforce does not follow it.');
        Assert.areEqual('/posts/2', errorResponse.response().getHeader('Location'), 'The target of the redirect should be readable from the response.');
    }

    @IsTest
    static void successStatusCodesByDefault() {
        // Setup
        Callout.mock(GetPostEndpoint.class).statusCode(199);
        Callout.mock(GetPostEndpoint.class).statusCode(200);
        Callout.mock(GetPostEndpoint.class).statusCode(299);
        Callout.mock(GetPostEndpoint.class).statusCode(300);

        List<Integer> successCodes = new List<Integer>();
        List<Integer> errorCodes = new List<Integer>();

        // Test
        for (Integer i = 0; i < 4; i++) {
            try {
                successCodes.add(Callout.send(new GetPostEndpoint(), 1).httpResponse().getStatusCode());
            } catch (Callout.ErrorResponseException e) {
                errorCodes.add(e.statusCode());
            }
        }

        // Verify
        Assert.areEqual(new List<Integer>{ 200, 299 }, successCodes, 'The status codes from 200 to 299 should be successful by default.');
        Assert.areEqual(new List<Integer>{ 199, 300 }, errorCodes, 'Every other status code should be an error by default.');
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
    static void apiErrorResponseTypeForEveryErrorCode() {
        // Setup
        List<Integer> statusCodes = new List<Integer>{ 300, 399, 400, 499, 500, 599 };

        for (Integer statusCode : statusCodes) {
            Callout.mock(GetPostEndpoint.class).statusCode(statusCode).body('{"message":"Failed"}');
        }

        Map<Integer, Object> errorByStatusCode = new Map<Integer, Object>();

        // Test
        for (Integer i = 0; i < statusCodes.size(); i++) {
            try {
                Callout.send(new GetPostEndpoint(), 1);
            } catch (Callout.ErrorResponseException e) {
                errorByStatusCode.put(e.statusCode(), e.error());
            }
        }

        // Verify
        for (Integer statusCode : statusCodes) {
            Assert.isInstanceOfType(errorByStatusCode.get(statusCode), ApiError.class, 'The status code ' + statusCode + ' should get the error response type of the API.');
        }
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
    static void apiSuccessCode() {
        // Setup
        Callout.mock(GetFeedEndpoint.class).statusCodeNotFound().body('{"title":"Empty feed"}');

        // Test
        Callout.Response response = Callout.send(new GetFeedEndpoint());

        // Verify
        Assert.areEqual(404, response.httpResponse().getStatusCode(), 'The success code of the API should be returned instead of thrown.');
        Assert.isInstanceOfType(response.body(), ApiError.class, 'The body should keep the response type of its status code.');
    }

    @IsTest
    static void apiSuccessCodes() {
        // Setup
        Callout.mock(GetFeedEndpoint.class).statusCode(302);
        Callout.mock(GetFeedEndpoint.class).statusCode(410);

        // Test
        Integer firstStatusCode = Callout.send(new GetFeedEndpoint()).httpResponse().getStatusCode();
        Integer secondStatusCode = Callout.send(new GetFeedEndpoint()).httpResponse().getStatusCode();

        // Verify
        Assert.areEqual(302, firstStatusCode, 'The first success code of the API should be returned instead of thrown.');
        Assert.areEqual(410, secondStatusCode, 'The second success code of the API should be returned instead of thrown.');
    }

    @IsTest
    static void apiErrorCode() {
        // Setup
        Callout.mock(GetFeedEndpoint.class).statusCode(206).body('{"message":"Feed is incomplete."}');

        Callout.ErrorResponseException errorResponse = null;

        // Test
        try {
            Callout.send(new GetFeedEndpoint());
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.areEqual(206, errorResponse?.statusCode(), 'The error code of the API should be thrown.');
        Assert.isInstanceOfType(errorResponse.error(), Post.class, 'The body should keep the response type of its status code.');
    }

    @IsTest
    static void apiErrorCodes() {
        // Setup
        Callout.mock(GetFeedEndpoint.class).statusCode(203);
        Callout.mock(GetFeedEndpoint.class).statusCode(207);

        List<Integer> statusCodes = new List<Integer>();

        // Test
        for (Integer i = 0; i < 2; i++) {
            try {
                Callout.send(new GetFeedEndpoint());
            } catch (Callout.ErrorResponseException e) {
                statusCodes.add(e.statusCode());
            }
        }

        // Verify
        Assert.areEqual(new List<Integer>{ 203, 207 }, statusCodes, 'Each error code of the API should be thrown.');
    }

    @IsTest
    static void endpointErrorCodeOverridesApi() {
        // Setup
        Callout.mock(GetHighlightsEndpoint.class).statusCodeNotFound();

        Callout.ErrorResponseException errorResponse = null;

        // Test
        try {
            Callout.send(new GetHighlightsEndpoint());
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.areEqual(404, errorResponse?.statusCode(), 'The error code of the endpoint should replace the success code of the API.');
    }

    @IsTest
    static void endpointSuccessCodeOverridesApi() {
        // Setup
        Callout.mock(GetHighlightsEndpoint.class).statusCode(206);

        // Test
        Callout.Response response = Callout.send(new GetHighlightsEndpoint());

        // Verify
        Assert.areEqual(206, response.httpResponse().getStatusCode(), 'The success code of the endpoint should replace the error code of the API.');
    }

    @IsTest
    static void endpointKeepsOtherStatusCodesOfApi() {
        // Setup
        Callout.mock(GetHighlightsEndpoint.class).statusCode(410);

        // Test
        Callout.Response response = Callout.send(new GetHighlightsEndpoint());

        // Verify
        Assert.areEqual(410, response.httpResponse().getStatusCode(), 'An endpoint with its own status codes should keep the other ones of the API.');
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
    static void redirectResponseIsLoggedByDefault() {
        // Setup
        TestLogger logger = new TestLogger();
        Callout.loggerLoader.logger = logger;
        Callout.mock(GetPostEndpoint.class).statusCode(302);

        Exception errorResponse = null;

        // Test
        try {
            Callout.send(new GetPostEndpoint(), 1);
        } catch (Callout.ErrorResponseException e) {
            errorResponse = e;
        }

        // Verify
        Assert.isNotNull(errorResponse, 'The redirect should be thrown.');
        Assert.areEqual(1, logger.results.size(), 'The redirect should be logged by default.');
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
    static void mutedErrorResponseReturnsException() {
        // Setup
        Callout.mock(TrackEventEndpoint.class).statusCodeInternalServerError().body('{"message":"Server Error"}');

        // Test
        Callout.Response response = Callout.send(new TrackEventEndpoint());

        // Verify
        Callout.ErrorResponseException errorResponse = (Callout.ErrorResponseException) response.exception();
        Assert.areEqual(500, errorResponse?.statusCode(), 'The muted exception should hold the status code of the error response.');
        Assert.areEqual('Server Error', ((ApiError) errorResponse?.error())?.message, 'The muted exception should hold the typed error.');
        Assert.areEqual('Status code 500: {"message":"Server Error"}', errorResponse?.getMessage(), 'The message of the muted exception should match the expected one.');
    }

    @IsTest
    static void mutedCalloutExceptionReturnsException() {
        // Setup
        Callout.mock(TrackEventEndpoint.class).throwsException(new CalloutException('Read timed out'));

        // Test
        Callout.Response response = Callout.send(new TrackEventEndpoint());

        // Verify
        Assert.isInstanceOfType(response.exception(), CalloutException.class, 'The response should hold the muted callout exception.');
        Assert.areEqual('Read timed out', response.exception().getMessage(), 'The message of the muted exception should match the expected one.');
    }

    @IsTest
    static void mutedEndpointReturnsNoExceptionAfterSuccess() {
        // Setup
        Callout.mock(TrackEventEndpoint.class).statusCodeAccepted().body('{"jobId":"J-1"}');

        // Test
        Callout.Response response = Callout.send(new TrackEventEndpoint());

        // Verify
        Assert.isNull(response.exception(), 'A successful response of a muted endpoint should have no exception.');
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
    static void mockStatusCodes() {
        // Setup
        Callout.mock(GetPostEndpoint.class).statusCodeOk();
        Callout.mock(GetPostEndpoint.class).statusCodeCreated();
        Callout.mock(GetPostEndpoint.class).statusCodeAccepted();
        Callout.mock(GetPostEndpoint.class).statusCodeNoContent();
        Callout.mock(GetPostEndpoint.class).statusCodeBadRequest();
        Callout.mock(GetPostEndpoint.class).statusCodeUnauthorized();
        Callout.mock(GetPostEndpoint.class).statusCodeForbidden();
        Callout.mock(GetPostEndpoint.class).statusCodeNotFound();
        Callout.mock(GetPostEndpoint.class).statusCodeMethodNotAllowed();
        Callout.mock(GetPostEndpoint.class).statusCodeInternalServerError();
        Callout.mock(GetPostEndpoint.class).statusCodeNotImplemented();
        Callout.mock(GetPostEndpoint.class).statusCodeBadGateway();
        Callout.mock(GetPostEndpoint.class).statusCodeServiceUnavailable();
        Callout.mock(GetPostEndpoint.class).statusCodeGatewayTimeout();
        Callout.mock(GetPostEndpoint.class).statusCode(409);

        List<Integer> statusCodes = new List<Integer>();

        // Test
        for (Integer i = 0; i < 15; i++) {
            try {
                statusCodes.add(Callout.send(new GetPostEndpoint(), 1).httpResponse().getStatusCode());
            } catch (Callout.ErrorResponseException e) {
                statusCodes.add(e.statusCode());
            }
        }

        // Verify
        Assert.areEqual(
            new List<Integer>{ 200, 201, 202, 204, 400, 401, 403, 404, 405, 500, 501, 502, 503, 504, 409 },
            statusCodes,
            'Each status code method should set its status code.'
        );
    }

    @IsTest
    static void mockContentTypes() {
        // Setup
        Callout.mock(GetPostEndpoint.class).contentTypePlainText();
        Callout.mock(GetPostEndpoint.class).contentTypeHtml();
        Callout.mock(GetPostEndpoint.class).contentTypeCsv();
        Callout.mock(GetPostEndpoint.class).contentTypeJson();
        Callout.mock(GetPostEndpoint.class).contentTypeXml();
        Callout.mock(GetPostEndpoint.class).contentTypePdf();
        Callout.mock(GetPostEndpoint.class).contentTypeFormUrlencoded();
        Callout.mock(GetPostEndpoint.class).contentType('image/png');

        List<String> contentTypes = new List<String>();

        // Test
        for (Integer i = 0; i < 8; i++) {
            contentTypes.add(Callout.send(new GetPostEndpoint(), 1).httpResponse().getHeader('Content-Type'));
        }

        // Verify
        Assert.areEqual(
            new List<String>{ 'text/plain', 'text/html', 'text/csv', 'application/json', 'application/xml', 'application/pdf', 'application/x-www-form-urlencoded', 'image/png' },
            contentTypes,
            'Each content type method should set its Content-Type header.'
        );
    }

    @IsTest
    static void mockBodies() {
        // Setup
        Callout.mock(GetPostEndpoint.class).body('{"title":"Text"}');
        Callout.mock(GetPostEndpoint.class).body(new Map<String, Object>{ 'title' => 'Object' });
        Callout.mock(GetPostEndpoint.class).body(Blob.valueOf('{"title":"Blob"}'));

        List<String> bodies = new List<String>();

        // Test
        for (Integer i = 0; i < 3; i++) {
            bodies.add(Callout.send(new GetPostEndpoint(), 1).httpResponse().getBody());
        }

        // Verify
        Assert.areEqual(
            new List<String>{ '{"title":"Text"}', '{"title":"Object"}', '{"title":"Blob"}' },
            bodies,
            'A text and a blob should be sent as they are, and an object as JSON.'
        );
    }

    @IsTest
    static void mockStatusAndHeader() {
        // Setup
        Callout.mock(GetPostEndpoint.class).status('All good').header('X-Request-Id', '42');

        // Test
        HttpResponse response = Callout.send(new GetPostEndpoint(), 1).httpResponse();

        // Verify
        Assert.areEqual('All good', response.getStatus(), 'The status text should be mocked.');
        Assert.areEqual('42', response.getHeader('X-Request-Id'), 'The header should be mocked.');
    }

    @IsTest
    static void mockStaticResourceThatDoesNotExist() {
        // Setup
        Exception missingResource = null;

        // Test
        try {
            Callout.mock(GetPostEndpoint.class).staticResource('CalloutLibMissingResource');
        } catch (Exception e) {
            missingResource = e;
        }

        // Verify
        Assert.isNotNull(missingResource, 'A static resource that does not exist should throw.');
        Assert.isTrue(missingResource.getMessage().contains('CalloutLibMissingResource'), 'The exception message should name the static resource.');
    }

    @IsTest
    static void mockThrowsExceptionByDefault() {
        // Setup
        Callout.mock(GetPostEndpoint.class).throwsException();

        Exception calloutException = null;

        // Test
        try {
            Callout.send(new GetPostEndpoint(), 1);
        } catch (CalloutException e) {
            calloutException = e;
        }

        // Verify
        Assert.isNotNull(calloutException, 'throwsException() without an exception should throw a CalloutException.');
    }

    @IsTest
    static void mockEmptyPathNextToAnotherPath() {
        // Setup
        Callout.mock(GetPartnersEndpoint.class).body('["Acme","Globex"]');
        Callout.mock(GetPartnerEndpoint.class).body('{"name":"Acme"}');

        // Test
        String partner = Callout.send(new GetPartnerEndpoint(), 7).httpResponse().getBody();
        String partners = Callout.send(new GetPartnersEndpoint()).httpResponse().getBody();

        // Verify
        Assert.areEqual('{"name":"Acme"}', partner, 'The endpoint with a path should get its own mock.');
        Assert.areEqual('["Acme","Globex"]', partners, 'The endpoint with an empty path should get its own mock.');
    }

    @IsTest
    static void mockTwoSystemsWithTheSamePath() {
        // Setup
        Callout.mock(GetPostsEndpoint.class).body('[{"title":"Own post"}]');
        Callout.mock(GetPartnerPostsEndpoint.class).body('[{"title":"Partner post"}]');

        // Test
        String partnerPosts = Callout.send(new GetPartnerPostsEndpoint()).httpResponse().getBody();
        String posts = Callout.send(new GetPostsEndpoint()).httpResponse().getBody();

        // Verify
        Assert.areEqual('[{"title":"Partner post"}]', partnerPosts, 'The second system should get its own mock.');
        Assert.areEqual('[{"title":"Own post"}]', posts, 'The first system should get its own mock.');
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

    public class PartnerApi implements Callout.Api {
        public Callout.ApiConfig config() {
            return Callout.NamedCredential('PartnerApi');
        }
    }

    public class GetPartnersEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.GetOn('');
        }

        public Callout.Api api() {
            return new PartnerApi();
        }
    }

    public class GetPartnerEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/{partnerId}');
        }

        public Callout.Api api() {
            return new PartnerApi();
        }

        public Endpoint.Params params(Object partnerId) {
            return Endpoint.Params().path('partnerId', partnerId);
        }
    }

    public class GetPartnerPostsEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/posts');
        }

        public Callout.Api api() {
            return new PartnerApi();
        }
    }

    public class GetProfileEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/profile');
        }

        public Callout.Api api() {
            return new ProfileApi();
        }
    }

    public class GetXmlProfileEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/profile.xml').header('Accept', 'application/xml');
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

    public class GetRatesEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/rates');
        }

        public Callout.Api api() {
            return new RatesApi();
        }
    }

    public class ExportRatesEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/rates/export');
        }

        public Callout.Api api() {
            return new RatesApi();
        }

        public Endpoint.Params params(Object format) {
            return Endpoint.Params().query('format', format);
        }
    }

    public class PaymentsApi implements Callout.Api {
        public Callout.ApiConfig config() {
            return Callout.NamedCredential('TestApi').clientCertificateName('PaymentsCertificate');
        }
    }

    public class GetPaymentsEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/payments');
        }

        public Callout.Api api() {
            return new PaymentsApi();
        }
    }

    public class GetPayoutsEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/payouts').clientCertificateName('PayoutsCertificate');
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

    public class CreateImportEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.PostOn('/imports').successResponseType(Post.class).errorResponseType(ValidationError.class);
        }

        public Callout.Api api() {
            return new GatewayApi();
        }
    }

    public class CreateExportEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.PostOn('/exports').responseTypeForCode(429, ExportLimit.class);
        }

        public Callout.Api api() {
            return new GatewayApi();
        }
    }

    public class FeedApi implements Callout.Api {
        public Callout.ApiConfig config() {
            return Callout.NamedCredential('TestApi')
                .errorResponseType(ApiError.class)
                .successCode(404)
                .successCodes(new Set<Integer>{ 302, 410 })
                .errorCode(206)
                .errorCodes(new Set<Integer>{ 203, 207 });
        }
    }

    public class GetFeedEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/feed').successResponseType(Post.class);
        }

        public Callout.Api api() {
            return new FeedApi();
        }
    }

    public class GetHighlightsEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/highlights').errorCode(404).successCode(206);
        }

        public Callout.Api api() {
            return new FeedApi();
        }
    }

    public class GetAuditEntriesEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/audit-entries');
        }

        public Callout.Api api() {
            return new AuditedApi();
        }
    }

    public class GetAuditSummaryEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/audit-summary').logErrors();
        }

        public Callout.Api api() {
            return new AuditedApi();
        }
    }

    public class GetStatsEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/stats');
        }

        public Callout.Api api() {
            return new MutedApi();
        }
    }

    public class GetReportEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/report');
        }

        public Callout.Api api() {
            return new ReportsApi();
        }
    }

    public class GetHealthEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/health');
        }

        public Callout.Api api() {
            return new HealthApi();
        }
    }

    public class GetCommentsEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/comments').logAll();
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class TrackEventEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.PostOn('/events').successResponseType(Job.class).muteExceptions();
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

    public class GetPostEndpoint implements Endpoint.Definition, Endpoint.Parameterized, Endpoint.OrgMockable {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/posts/{postId}').description('Get Post').timeout(20000).header('Content-Type', 'application/json').successResponseType(Post.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Params params(Object postId) {
            return Endpoint.Params().path('postId', postId);
        }

        public List<Endpoint.OrgMock> orgMocks() {
            return new List<Endpoint.OrgMock>{ Endpoint.OrgMock('Found').statusCodeOk().body('{"id":1,"title":"Org mock"}').asDefault() };
        }
    }

    public class GetPostsEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/posts').successResponseType(List<Post>.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }
    }

    public class CreatePostEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.PostOn('/posts')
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

    public class DeletePostEndpoint implements Endpoint.Definition, Endpoint.Parameterized {
        public Endpoint.Config config() {
            return Endpoint.DeleteOn('/posts/{postId}').successResponseType(Post.class);
        }

        public Callout.Api api() {
            return new TestApi();
        }

        public Endpoint.Params params(Object postId) {
            return Endpoint.Params().path('postId', postId);
        }
    }

    public class DownloadFileEndpoint implements Endpoint.Definition {
        public Endpoint.Config config() {
            return Endpoint.GetOn('/files/report.pdf');
        }

        public Callout.Api api() {
            return new TestApi();
        }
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
