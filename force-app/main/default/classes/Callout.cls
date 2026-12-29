/**
 * Copyright (c) 2027 Beyond The Cloud Sp. z o.o. (BeyondTheCloud.Dev)
 * Licensed under the MIT License (https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/LICENSE)
 *
 * v0.3.0
 *
 * PMD False Positives:
 * - ApexDoc: Variable names are self-documented.
 * - ExcessiveClassLength: It is a library and we tried to put everything into ONE class
 * - CognitiveComplexity: It is a library and we tried to put everything into ONE class
 * - PropertyNamingConventions: It was intentional to make the lib more fluent and readable
 * - FieldDeclarationsShouldBeAtStart: Developer who uses lib should see what's important at start
 * - LocalVariableNamingConventions: Local constants are written in UPPER_CASE, the same as class constants
 **/
@SuppressWarnings(
    'PMD.ApexDoc,PMD.ExcessiveClassLength,PMD.CognitiveComplexity,PMD.PropertyNamingConventions,PMD.FieldDeclarationsShouldBeAtStart,PMD.LocalVariableNamingConventions'
)
public abstract without sharing class Callout implements Callable {
    private interface Callable {
        // Api Config
        ApiConfig NamedCredential(String name);
        // Execute Callouts
        Response send(Endpoint.Definition endpoint);
        Response send(Endpoint.Definition endpoint, Object input);
        // Unit Tests
        Mock mock(System.Type endpointType);
    }

    public static ApiConfig NamedCredential(String name) {
        return new CalloutApiConfig().namedCredential(name);
    }

    public static Response send(Endpoint.Definition endpoint) {
        return send(endpoint, null);
    }

    public static Response send(Endpoint.Definition endpoint, Object input) {
        return new Dispatcher().dispatch(endpoint, input);
    }

    // main

    public interface Api {
        ApiConfig config();
    }

    // additional

    public interface ApiConfig {
        ApiConfig namedCredential(String name);
        ApiConfig description(String text);
        ApiConfig timeout(Integer timeout);
        ApiConfig header(String name, String value);
        ApiConfig query(String name, Object value);
        ApiConfig clientCertificateName(String certificateName);
        ApiConfig errorResponseType(System.Type type);
        ApiConfig responseTypeForCode(Integer statusCode, System.Type type);
        ApiConfig successCode(Integer statusCode);
        ApiConfig successCodes(Set<Integer> statusCodes);
        ApiConfig errorCode(Integer statusCode);
        ApiConfig errorCodes(Set<Integer> statusCodes);
        ApiConfig logAll();
        ApiConfig logErrors();
        ApiConfig logNothing();
        ApiConfig muteExceptions();
    }

    public interface Response {
        Object body();
        Map<String, Object> bodyAsMap();
        Blob bodyAsBlob();
        HttpResponse httpResponse();
        Exception exception();
    }

    public interface Logger {
        void log(Result result);
    }

    public interface Result {
        Endpoint.Definition endpoint();
        HttpRequest request();
        HttpResponse response();
        Exception exception();
    }

    public interface Mock {
        Mock body(Object body);
        Mock body(String body);
        Mock body(Blob body);
        Mock staticResource(String staticResourceName);
        Mock contentTypePlainText();
        Mock contentTypeHtml();
        Mock contentTypeCsv();
        Mock contentTypeJson();
        Mock contentTypeXml();
        Mock contentTypePdf();
        Mock contentTypeFormUrlencoded();
        Mock contentType(String contentType);
        Mock statusCodeOk();
        Mock statusCodeCreated();
        Mock statusCodeAccepted();
        Mock statusCodeNoContent();
        Mock statusCodeBadRequest();
        Mock statusCodeUnauthorized();
        Mock statusCodeForbidden();
        Mock statusCodeNotFound();
        Mock statusCodeMethodNotAllowed();
        Mock statusCodeInternalServerError();
        Mock statusCodeNotImplemented();
        Mock statusCodeBadGateway();
        Mock statusCodeServiceUnavailable();
        Mock statusCodeGatewayTimeout();
        Mock statusCode(Integer statusCode);
        Mock status(String status);
        Mock header(String name, String value);
        Mock throwsException();
        Mock throwsException(Exception error);
    }

    @TestVisible
    private static Mock mock(System.Type endpointType) {
        Endpoint.Definition endpoint = (Endpoint.Definition) endpointType.newInstance();
        CalloutApiConfig apiConfig = (CalloutApiConfig) endpoint.api().config();
        Endpoint.CalloutEndpointConfig endpointConfig = (Endpoint.CalloutEndpointConfig) endpoint.config();
        String url = 'callout:' + apiConfig.builder.endpoint.namedCredential + endpointConfig.builder.endpoint.path.substringBefore('{');

        HttpMock.HttpStubbing stubbing = new HttpMock().whenMethodOn(endpointConfig.builder.method.name, url);
        stubbing.mock();

        return new EndpointMock(stubbing);
    }

    // Implementation

    @TestVisible
    private static LoggerLoader loggerLoader = new LoggerLoader();
    private static CurrentOrg currentOrg = new CurrentOrg();

    public enum LogScope {
        ALL,
        ERRORS,
        NOTHING
    }

    private enum OrgType {
        SCRATCH,
        SANDBOX,
        PRODUCTION
    }

    private class Dispatcher {
        private HttpRequest request = new HttpRequest();
        private ErrorHandler errorHandler = new ErrorHandler();

        public Response dispatch(Endpoint.Definition endpoint, Object input) {
            CalloutApiConfig apiConfig = (CalloutApiConfig) endpoint.api().config();
            Endpoint.CalloutEndpointConfig endpointConfig = (Endpoint.CalloutEndpointConfig) endpoint.config();
            Endpoint.RequestParams params = (Endpoint.RequestParams) params(endpoint, input);

            new RequestBuilder().mergeWith(apiConfig?.builder).mergeWith(endpointConfig?.builder).mergeWith(params?.builder).applyTo(this.request);

            this.errorHandler.setLogScope(endpointConfig, apiConfig);
            this.errorHandler.setAreExceptionsMuted(endpointConfig, apiConfig);
            this.errorHandler.setIsErrorByStatusCode(endpointConfig, apiConfig);

            try {
                HttpResponse response = activeOrgMock(endpoint, endpointConfig)?.respond() ?? sendRequest(endpoint);
                return toResponse(response, responseType(apiConfig, endpointConfig, response.getStatusCode()));
            } catch (CalloutException e) {
                return this.errorHandler.muteOrRethrow(e);
            } catch (ErrorResponseException e) {
                return this.errorHandler.muteOrRethrow(e);
            }
        }

        private Endpoint.Params params(Endpoint.Definition endpoint, Object input) {
            if (endpoint instanceof Endpoint.Parameterized) {
                return ((Endpoint.Parameterized) endpoint).params(input);
            }

            return new Endpoint.RequestParams().body(input);
        }

        private Endpoint.OrgMockResponse activeOrgMock(Endpoint.Definition endpoint, Endpoint.CalloutEndpointConfig endpointConfig) {
            if (Test.isRunningTest() || currentOrg.orgType == OrgType.PRODUCTION) {
                return null;
            }

            if (currentOrg.orgType == OrgType.SANDBOX && !endpointConfig.isMockedInSandboxes) {
                return null;
            }

            if (!(endpoint instanceof Endpoint.OrgMockable)) {
                return null;
            }

            for (Endpoint.OrgMock orgMock : ((Endpoint.OrgMockable) endpoint).orgMocks() ?? new List<Endpoint.OrgMock>()) {
                Endpoint.OrgMockResponse orgMockResponse = (Endpoint.OrgMockResponse) orgMock;
                
                if (orgMockResponse?.isDefault == true) {
                    return orgMockResponse;
                }
            }

            return null;
        }

        private HttpResponse sendRequest(Endpoint.Definition endpoint) {
            HttpResponse response;

            try {
                response = new Http().send(this.request);
            } catch (Exception e) {
                this.errorHandler.log(new CalloutResult(endpoint).request(this.request).exception(e));
                throw e;
            }

            this.errorHandler.log(new CalloutResult(endpoint).request(this.request).response(response));

            return response;
        }

        private System.Type responseType(CalloutApiConfig apiConfig, Endpoint.CalloutEndpointConfig endpointConfig, Integer statusCode) {
            String code = String.valueOf(statusCode);
            String codeGroup = code.left(1) + 'XX';

            System.Type typeForCode = endpointConfig.responseTypeByStatusCode.get(code) ?? apiConfig.responseTypeByStatusCode.get(code);
            System.Type typeForGroup = endpointConfig.responseTypeByStatusCode.get(codeGroup) ?? apiConfig.responseTypeByStatusCode.get(codeGroup);

            return typeForCode ?? typeForGroup;
        }

        private Response toResponse(HttpResponse response, System.Type responseType) {
            this.errorHandler.validate(response, responseType);

            return new CalloutResponse(response, responseType);
        }
    }

    private class ErrorHandler {
        private LogScope logScope;
        private Boolean areExceptionsMuted;
        private Map<String, Boolean> isErrorByStatusCode;

        public void setLogScope(Endpoint.CalloutEndpointConfig endpointConfig, CalloutApiConfig apiConfig) {
            this.logScope = endpointConfig.logScope ?? apiConfig.logScope ?? Callout.LogScope.ERRORS;
        }

        public void setAreExceptionsMuted(Endpoint.CalloutEndpointConfig endpointConfig, CalloutApiConfig apiConfig) {
            this.areExceptionsMuted = endpointConfig.areExceptionsMuted || apiConfig.areExceptionsMuted;
        }

        public void setIsErrorByStatusCode(Endpoint.CalloutEndpointConfig endpointConfig, CalloutApiConfig apiConfig) {
            this.isErrorByStatusCode = new Map<String, Boolean>(apiConfig.isErrorByStatusCode);
            this.isErrorByStatusCode.putAll(endpointConfig.isErrorByStatusCode);
        }

        public Response muteOrRethrow(Exception error) {
            if (this.areExceptionsMuted) {
                return new CalloutResponse(error);
            }

            throw error;
        }

        public void validate(HttpResponse response, System.Type responseType) {
            if (isError(response.getStatusCode())) {
                throw new ErrorResponseException(response, deserializeError(response, responseType));
            }
        }

        private Object deserializeError(HttpResponse response, System.Type responseType) {
            try {
                return new CalloutResponse(response, responseType).body();
            } catch (JSONException e) {
                return null;
            }
        }

        public void log(CalloutResult result) {
            Boolean isFailure = result.exception() != null || isError(result.response().getStatusCode());

            if (this.logScope == Callout.LogScope.ALL || (this.logScope == Callout.LogScope.ERRORS && isFailure)) {
                loggerLoader.logger?.log(result);
            }
        }

        private Boolean isError(Integer statusCode) {
            String code = String.valueOf(statusCode);

            return this.isErrorByStatusCode.get(code) ?? this.isErrorByStatusCode.get(code.left(1) + 'XX') ?? true;
        }
    }

    public class ErrorResponseException extends Exception {
        private HttpResponse response;
        private Object error;

        public ErrorResponseException(HttpResponse response, Object error) {
            this.response = response;
            this.error = error;
            this.setMessage(this.messageOf(response));
        }

        public Integer statusCode() {
            return this.response?.getStatusCode();
        }

        public Object error() {
            return this.error;
        }

        public HttpResponse response() {
            return this.response;
        }

        private String messageOf(HttpResponse response) {
            String statusCodeText = 'Status code ' + response.getStatusCode();
            final Integer MAX_BODY_LENGTH_IN_ERROR_MESSAGE = 1000;

            if (String.isBlank(response.getBody())) {
                return statusCodeText;
            }

            return statusCodeText + ': ' + response.getBody().abbreviate(MAX_BODY_LENGTH_IN_ERROR_MESSAGE);
        }
    }

    private without sharing class CurrentOrg {
        public OrgType orgType;

        public CurrentOrg() {
            Organization organization = [SELECT IsSandbox, TrialExpirationDate FROM Organization WITH SYSTEM_MODE LIMIT 1];

            if (organization.IsSandbox && organization.TrialExpirationDate != null) {
                this.orgType = Callout.OrgType.SCRATCH;
            } else if (organization.IsSandbox) {
                this.orgType = Callout.OrgType.SANDBOX;
            } else {
                this.orgType = Callout.OrgType.PRODUCTION;
            }
        }
    }

    @TestVisible
    private without sharing class LoggerLoader {
        public Logger logger;

        public LoggerLoader() {
            String className = Callout.class.getName(); // 'Callout' or 'btcdev.Callout' when namespaced
            String namespacePrefix = className.contains('.') ? className.substringBefore('.') : null;

            List<ApexTypeImplementor> implementors = [
                SELECT ClassName, ClassNamespacePrefix
                FROM ApexTypeImplementor
                WHERE InterfaceName = 'Callout.Logger' AND InterfaceNamespacePrefix = :namespacePrefix AND IsConcrete = TRUE
                WITH SYSTEM_MODE
                LIMIT 1
            ];

            if (implementors.isEmpty()) {
                return;
            }

            this.logger = (Callout.Logger) Type.forName(implementors[0].ClassNamespacePrefix, implementors[0].ClassName).newInstance();
        }
    }

    private class EndpointMock implements Mock {
        private HttpMock.HttpStubbing stubbing;

        public EndpointMock(HttpMock.HttpStubbing stubbing) {
            this.stubbing = stubbing;
        }

        public Mock body(Object body) {
            this.stubbing.body(body);
            return this;
        }

        public Mock body(String body) {
            this.stubbing.body(body);
            return this;
        }

        public Mock body(Blob body) {
            this.stubbing.body(body);
            return this;
        }

        public Mock staticResource(String staticResourceName) {
            this.stubbing.staticResource(staticResourceName);
            return this;
        }

        public Mock contentTypePlainText() {
            this.stubbing.contentTypePlainText();
            return this;
        }

        public Mock contentTypeHtml() {
            this.stubbing.contentTypeHtml();
            return this;
        }

        public Mock contentTypeCsv() {
            this.stubbing.contentTypeCsv();
            return this;
        }

        public Mock contentTypeJson() {
            this.stubbing.contentTypeJson();
            return this;
        }

        public Mock contentTypeXml() {
            this.stubbing.contentTypeXml();
            return this;
        }

        public Mock contentTypePdf() {
            this.stubbing.contentTypePdf();
            return this;
        }

        public Mock contentTypeFormUrlencoded() {
            this.stubbing.contentTypeFormUrlencoded();
            return this;
        }

        public Mock contentType(String contentType) {
            this.stubbing.contentType(contentType);
            return this;
        }

        public Mock statusCodeOk() {
            this.stubbing.statusCodeOk();
            return this;
        }

        public Mock statusCodeCreated() {
            this.stubbing.statusCodeCreated();
            return this;
        }

        public Mock statusCodeAccepted() {
            this.stubbing.statusCodeAccepted();
            return this;
        }

        public Mock statusCodeNoContent() {
            this.stubbing.statusCodeNoContent();
            return this;
        }

        public Mock statusCodeBadRequest() {
            this.stubbing.statusCodeBadRequest();
            return this;
        }

        public Mock statusCodeUnauthorized() {
            this.stubbing.statusCodeUnauthorized();
            return this;
        }

        public Mock statusCodeForbidden() {
            this.stubbing.statusCodeForbidden();
            return this;
        }

        public Mock statusCodeNotFound() {
            this.stubbing.statusCodeNotFound();
            return this;
        }

        public Mock statusCodeMethodNotAllowed() {
            this.stubbing.statusCodeMethodNotAllowed();
            return this;
        }

        public Mock statusCodeInternalServerError() {
            this.stubbing.statusCodeInternalServerError();
            return this;
        }

        public Mock statusCodeNotImplemented() {
            this.stubbing.statusCodeNotImplemented();
            return this;
        }

        public Mock statusCodeBadGateway() {
            this.stubbing.statusCodeBadGateway();
            return this;
        }

        public Mock statusCodeServiceUnavailable() {
            this.stubbing.statusCodeServiceUnavailable();
            return this;
        }

        public Mock statusCodeGatewayTimeout() {
            this.stubbing.statusCodeGatewayTimeout();
            return this;
        }

        public Mock statusCode(Integer statusCode) {
            this.stubbing.statusCode(statusCode);
            return this;
        }

        public Mock status(String status) {
            this.stubbing.status(status);
            return this;
        }

        public Mock header(String name, String value) {
            this.stubbing.header(name, value);
            return this;
        }

        public Mock throwsException() {
            this.stubbing.throwsException();
            return this;
        }

        public Mock throwsException(Exception error) {
            this.stubbing.throwsException(error);
            return this;
        }
    }

    private class CalloutApiConfig implements ApiConfig {
        private RequestBuilder builder = new RequestBuilder();
        private String description;
        private Map<String, System.Type> responseTypeByStatusCode = new Map<String, System.Type>();
        private Map<String, Boolean> isErrorByStatusCode = new Map<String, Boolean>();
        private LogScope logScope;
        private Boolean areExceptionsMuted = false;

        public ApiConfig namedCredential(String name) {
            this.builder.endpoint.namedCredential(name);
            return this;
        }

        public ApiConfig description(String text) {
            this.description = text;
            return this;
        }

        public ApiConfig timeout(Integer timeout) {
            this.builder.timeout.set(timeout);
            return this;
        }

        public ApiConfig header(String name, String value) {
            this.builder.headers.set(name, value);
            return this;
        }

        public ApiConfig query(String name, Object value) {
            this.builder.endpoint.queryParam(name, value);
            return this;
        }

        public ApiConfig clientCertificateName(String certificateName) {
            this.builder.clientCertificate.set(certificateName);
            return this;
        }

        public ApiConfig errorResponseType(System.Type type) {
            this.responseTypeByStatusCode.put('3XX', type);
            this.responseTypeByStatusCode.put('4XX', type);
            this.responseTypeByStatusCode.put('5XX', type);
            return this;
        }

        public ApiConfig responseTypeForCode(Integer statusCode, System.Type type) {
            this.responseTypeByStatusCode.put(String.valueOf(statusCode), type);
            return this;
        }

        public ApiConfig successCode(Integer statusCode) {
            this.isErrorByStatusCode.put(String.valueOf(statusCode), false);
            return this;
        }

        public ApiConfig successCodes(Set<Integer> statusCodes) {
            for (Integer statusCode : statusCodes) {
                this.successCode(statusCode);
            }

            return this;
        }

        public ApiConfig errorCode(Integer statusCode) {
            this.isErrorByStatusCode.put(String.valueOf(statusCode), true);
            return this;
        }

        public ApiConfig errorCodes(Set<Integer> statusCodes) {
            for (Integer statusCode : statusCodes) {
                this.errorCode(statusCode);
            }

            return this;
        }

        public ApiConfig logAll() {
            return logScope(Callout.LogScope.ALL);
        }

        public ApiConfig logErrors() {
            return logScope(Callout.LogScope.ERRORS);
        }

        public ApiConfig logNothing() {
            return logScope(Callout.LogScope.NOTHING);
        }

        private ApiConfig logScope(LogScope scope) {
            this.logScope = scope;
            return this;
        }

        public ApiConfig muteExceptions() {
            this.areExceptionsMuted = true;
            return this;
        }
    }

    private interface RequestPart {
        void mergeWith(RequestPart part);
        void applyTo(HttpRequest request);
    }

    public class RequestBuilder {
        private List<RequestPart> parts = new RequestPart[7];
        private List<System.Type> partTypes = new List<System.Type>{
            RequestEndpoint.class,
            RequestMethod.class,
            RequestHeaders.class,
            RequestBody.class,
            RequestTimeout.class,
            RequestCompression.class,
            RequestClientCertificate.class
        };

        public RequestBuilder() {
            this.parts.set(0, new RequestEndpoint());
        }

        public RequestEndpoint endpoint {
            get {
                return (RequestEndpoint) this.parts[0];
            }
        }

        public RequestMethod method {
            get {
                return (RequestMethod) this.getPart(1);
            }
        }

        public RequestHeaders headers {
            get {
                return (RequestHeaders) this.getPart(2);
            }
        }

        public RequestBody body {
            get {
                return (RequestBody) this.getPart(3);
            }
        }

        public RequestTimeout timeout {
            get {
                return (RequestTimeout) this.getPart(4);
            }
        }

        public RequestCompression compression {
            get {
                return (RequestCompression) this.getPart(5);
            }
        }

        public RequestClientCertificate clientCertificate {
            get {
                return (RequestClientCertificate) this.getPart(6);
            }
        }

        private RequestPart getPart(Integer position) {
            if (this.parts[position] == null) {
                this.parts.set(position, (RequestPart) this.partTypes[position].newInstance());
            }

            return this.parts[position];
        }

        public RequestBuilder mergeWith(RequestBuilder other) {
            if (other == null) {
                return this;
            }

            for (Integer position = 0; position < other.parts.size(); position++) {
                if (other.parts[position] != null) {
                    this.getPart(position).mergeWith(other.parts[position]);
                }
            }

            return this;
        }

        public void applyTo(HttpRequest request) {
            for (RequestPart part : this.parts) {
                part?.applyTo(request);
            }
        }
    }

    public class RequestEndpoint implements RequestPart {
        private String namedCredential;
        private String path;
        private Map<String, String> pathParams = new Map<String, String>();
        private Map<String, String> queryParams = new Map<String, String>();

        public void namedCredential(String name) {
            this.namedCredential = name;
        }

        public void path(String path) {
            this.path = String.isEmpty(path) || path.startsWith('/') ? path : '/' + path;
        }

        public void pathParam(String name, Object value) {
            if (value != null) {
                this.pathParams.put(name, this.toText(value));
            }
        }

        public void queryParam(String name, Object value) {
            if (value != null) {
                this.queryParams.put(name, this.urlEncode(name) + '=' + this.urlEncode(value));
            }
        }

        public void mergeWith(RequestPart part) {
            RequestEndpoint other = (RequestEndpoint) part;
            this.namedCredential = other.namedCredential ?? this.namedCredential;
            this.path = other.path ?? this.path;
            this.pathParams.putAll(other.pathParams);
            this.queryParams.putAll(other.queryParams);
        }

        public void applyTo(HttpRequest request) {
            String endpoint = 'callout:' + this.namedCredential + this.resolvedPath();

            if (!this.queryParams.isEmpty()) {
                String separator = endpoint.contains('?') ? '&' : '?';
                endpoint += separator + String.join(this.queryParams.values(), '&');
            }

            request.setEndpoint(endpoint);
        }

        private String resolvedPath() {
            if (this.path == null) {
                throw new IllegalArgumentException('Missing method and path in the endpoint config. Call getOn(), postOn(), putOn(), patchOn() or deleteOn().');
            }

            String resolvedPath = this.path;

            for (String name : this.pathParams.keySet()) {
                String placeholder = '{' + name + '}';
                String value = this.pathParams.get(name);

                if (!resolvedPath.contains(placeholder)) {
                    continue;
                }

                if (String.isBlank(value) || value == '.' || value == '..') {
                    throw new IllegalArgumentException('Invalid value "' + value + '" for the path placeholder ' + placeholder + ' in ' + this.path + '.');
                }

                resolvedPath = resolvedPath.replace(placeholder, this.urlEncode(value).replace('+', '%20'));
            }

            if (resolvedPath.contains('{')) {
                throw new IllegalArgumentException('Missing value for the path placeholder {' + resolvedPath.substringBetween('{', '}') + '} in ' + this.path + '.');
            }

            return resolvedPath;
        }

        private String urlEncode(Object value) {
            return EncodingUtil.urlEncode(this.toText(value), 'UTF-8');
        }

        private String toText(Object value) {
            if (value instanceof Date) {
                return String.valueOf((Date) value);
            }

            if (value instanceof Datetime) {
                return ((Datetime) value).formatGmt('yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'');
            }

            if (value instanceof Decimal) {
                return ((Decimal) value).toPlainString();
            }

            return String.valueOf(value);
        }
    }

    public class RequestMethod implements RequestPart {
        private String name;

        public void set(String name) {
            this.name = name;
        }

        public void mergeWith(RequestPart part) {
            this.name = ((RequestMethod) part).name ?? this.name;
        }

        public void applyTo(HttpRequest request) {
            request.setMethod(this.name);
        }
    }

    public class RequestHeaders implements RequestPart {
        private Map<String, String> headers = new Map<String, String>();

        public void set(String name, String value) {
            if (value == null) {
                return;
            }

            for (String existingName : new Set<String>(this.headers.keySet())) {
                if (existingName.equalsIgnoreCase(name)) {
                    this.headers.remove(existingName);
                }
            }

            this.headers.put(name, value);
        }

        public void mergeWith(RequestPart part) {
            RequestHeaders other = (RequestHeaders) part;

            for (String name : other.headers.keySet()) {
                this.set(name, other.headers.get(name));
            }
        }

        public void applyTo(HttpRequest request) {
            for (String name : this.headers.keySet()) {
                request.setHeader(name, this.headers.get(name));
            }
        }
    }

    public class RequestBody implements RequestPart {
        private Object body;

        public void set(Object body) {
            this.body = body;
        }

        public void mergeWith(RequestPart part) {
            this.body = ((RequestBody) part).body ?? this.body;
        }

        public void applyTo(HttpRequest request) {
            if (this.body instanceof Blob) {
                request.setBodyAsBlob((Blob) this.body);
            } else if (this.body instanceof Dom.Document) {
                request.setBodyDocument((Dom.Document) this.body);
            } else if (this.body != null) {
                request.setBody((String) this.body);
            }
        }
    }

    public class RequestTimeout implements RequestPart {
        private Integer timeout;

        public void set(Integer timeout) {
            this.timeout = timeout ?? this.timeout;
        }

        public void mergeWith(RequestPart part) {
            this.timeout = ((RequestTimeout) part).timeout ?? this.timeout;
        }

        public void applyTo(HttpRequest request) {
            if (this.timeout != null) {
                request.setTimeout(this.timeout);
            }
        }
    }

    public class RequestCompression implements RequestPart {
        private Boolean isCompressed = false;

        public void compressed() {
            this.isCompressed = true;
        }

        public void mergeWith(RequestPart part) {
            this.isCompressed = ((RequestCompression) part).isCompressed;
        }

        public void applyTo(HttpRequest request) {
            request.setCompressed(this.isCompressed);
        }
    }

    public class RequestClientCertificate implements RequestPart {
        private String name;

        public void set(String name) {
            this.name = name;
        }

        public void mergeWith(RequestPart part) {
            this.name = ((RequestClientCertificate) part).name ?? this.name;
        }

        public void applyTo(HttpRequest request) {
            if (this.name != null) {
                request.setClientCertificateName(this.name);
            }
        }
    }

    private class CalloutResponse implements Response {
        private HttpResponse response;
        private System.Type responseType;
        private Exception error;

        public CalloutResponse(Exception error) {
            this.error = error;
        }

        public CalloutResponse(HttpResponse response, System.Type responseType) {
            this.response = response;
            this.responseType = responseType;
        }

        public Object body() {
            String body = this.response?.getBody();

            if (String.isBlank(body) || this.responseType == null) {
                return null;
            }

            if (new Set<System.Type>{ Map<String, Object>.class, List<Object>.class, Object.class }.contains(this.responseType)) {
                return JSON.deserializeUntyped(body);
            }

            return JSON.deserialize(body, this.responseType);
        }

        public Map<String, Object> bodyAsMap() {
            String body = this.response?.getBody();

            if (String.isBlank(body)) {
                return null;
            }

            return (Map<String, Object>) JSON.deserializeUntyped(body);
        }

        public Blob bodyAsBlob() {
            return this.response?.getBodyAsBlob();
        }

        public HttpResponse httpResponse() {
            return this.response;
        }

        public Exception exception() {
            return this.error;
        }
    }

    private class CalloutResult implements Result {
        private Exception error;
        private Endpoint.Definition endpoint;
        private HttpRequest request;
        private HttpResponse response;

        public CalloutResult(Endpoint.Definition endpoint) {
            this.endpoint = endpoint;
        }

        public CalloutResult request(HttpRequest request) {
            this.request = request;
            return this;
        }

        public CalloutResult response(HttpResponse response) {
            this.response = response;
            return this;
        }

        public CalloutResult exception(Exception error) {
            this.error = error;
            return this;
        }

        public Endpoint.Definition endpoint() {
            return this.endpoint;
        }

        public HttpRequest request() {
            return this.request;
        }

        public HttpResponse response() {
            return this.response;
        }

        public Exception exception() {
            return this.error;
        }
    }
}
