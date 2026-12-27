/**
 * Copyright (c) 2027 Beyond The Cloud Sp. z o.o. (BeyondTheCloud.Dev)
 * Licensed under the MIT License (https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/LICENSE)
 *
 * v0.1.0
 *
 * PMD False Positives:
 * - ApexDoc: Variable names are self-documented.
 * - ExcessiveClassLength: It is a library and we tried to put everything into ONE class
 * - CognitiveComplexity: It is a library and we tried to put everything into ONE class
 * - PropertyNamingConventions: It was intentional to make the lib more fluent and readable
 * - FieldDeclarationsShouldBeAtStart: Developer who uses lib should see what's important at start
 * - LocalVariableNamingConventions: Local constants are written in UPPER_CASE, the same as class constants
 * - AvoidBooleanMethodParameters: RequestCompression.set(Boolean) mirrors HttpRequest.setCompressed(Boolean)
 * - EmptyStatementBlock: CalloutResponse needs an empty constructor for a muted response
 **/
@SuppressWarnings(
    'PMD.ApexDoc,PMD.ExcessiveClassLength,PMD.CognitiveComplexity,PMD.PropertyNamingConventions,PMD.FieldDeclarationsShouldBeAtStart,PMD.LocalVariableNamingConventions,PMD.AvoidBooleanMethodParameters,PMD.EmptyStatementBlock'
)
global abstract without sharing class Callout implements Callable {
    private interface Callable {
        // Api Config
        ApiConfig NamedCredential(String name);
        // Endpoint Config
        EndpointConfig GetOn(String path);
        EndpointConfig PostOn(String path);
        EndpointConfig PutOn(String path);
        EndpointConfig PatchOn(String path);
        EndpointConfig DeleteOn(String path);
        // Parameterized Callouts
        Params Params();
        // Execute Callouts
        Response send(Callout.Endpoint endpoint);
        Response send(Callout.Endpoint endpoint, Object input);
        // Unit Tests
        HttpMock.HttpStubbing mock(System.Type endpointType);
    }

    global static ApiConfig NamedCredential(String name) {
        return new CalloutApiConfig().namedCredential(name);
    }

    global static EndpointConfig GetOn(String path) {
        return new CalloutEndpointConfig().getOn(path);
    }

    global static EndpointConfig PostOn(String path) {
        return new CalloutEndpointConfig().postOn(path);
    }

    global static EndpointConfig PutOn(String path) {
        return new CalloutEndpointConfig().putOn(path);
    }

    global static EndpointConfig PatchOn(String path) {
        return new CalloutEndpointConfig().patchOn(path);
    }

    global static EndpointConfig DeleteOn(String path) {
        return new CalloutEndpointConfig().deleteOn(path);
    }

    global static Params Params() {
        return new RequestParams();
    }

    global static OrgMock OrgMock(String name) {
        return new OrgMockResponse(name);
    }

    global static Response send(Callout.Endpoint endpoint) {
        return send(endpoint, null);
    }

    global static Response send(Callout.Endpoint endpoint, Object input) {
        return new Dispatcher().dispatch(endpoint, input);
    }

    // main

    global interface Api {
        ApiConfig config();
    }

    global interface Endpoint {
        Api api();
        EndpointConfig config();
    }

    // secondary

    global interface Parameterized {
        Params params(Object input);
    }

    global interface OrgMockable {
        List<OrgMock> orgMocks();
    }

    // additional

    global interface ApiConfig {
        ApiConfig namedCredential(String name);
        ApiConfig description(String text);
        ApiConfig timeout(Integer timeout);
        ApiConfig header(String name, String value);
        ApiConfig query(String name, Object value);
        ApiConfig clientCertificateName(String certificateName);
        ApiConfig errorResponseType(System.Type type);
        ApiConfig responseTypeForCode(Integer statusCode, System.Type type);
        ApiConfig logAll();
        ApiConfig logErrors();
        ApiConfig logNothing();
        ApiConfig muteExceptions();
    }

    global interface EndpointConfig {
        EndpointConfig description(String description);
        EndpointConfig timeout(Integer timeout);
        EndpointConfig header(String name, String value);
        EndpointConfig compressed();
        EndpointConfig clientCertificateName(String certificateName);
        EndpointConfig requestType(System.Type type);
        EndpointConfig successResponseType(System.Type type);
        EndpointConfig errorResponseType(System.Type type);
        EndpointConfig responseTypeForCode(Integer statusCode, System.Type type);
        EndpointConfig logAll();
        EndpointConfig logErrors();
        EndpointConfig logNothing();
        EndpointConfig muteExceptions();
    }

    global interface Params {
        Params path(String name, Object value);
        Params query(String name, Object value);
        Params header(String name, String value);
        Params body(Object body);
        Params bodyAsBlob(Blob body);
        Params bodyDocument(Dom.Document body);
        Params bodyAsForm(Map<String, Object> fields);
    }

    global interface Response {
        Object body();
        Map<String, Object> bodyAsMap();
        Blob bodyAsBlob();
        HttpResponse httpResponse();
    }

    global interface Logger {
        void log(Result result);
    }

    global interface Result {
        Endpoint endpoint();
        HttpRequest request();
        HttpResponse response();
        Exception exception();
    }

    global interface OrgMock {
        OrgMock statusCode(Integer statusCode);
        OrgMock statusCodeOk();
        OrgMock statusCodeCreated();
        OrgMock statusCodeNotFound();
        OrgMock statusCodeInternalServerError();
        OrgMock body(Object body);
        OrgMock header(String name, String value);
        OrgMock throwsException(Exception error);
        OrgMock asDefault();
    }

    global static HttpMock.HttpStubbing mock(System.Type endpointType) {
        CalloutEndpointConfig endpointConfig = (CalloutEndpointConfig) ((Endpoint) endpointType.newInstance()).config();
        String path = endpointConfig.builder.endpoint.path.substringBefore('{');
        HttpMock httpMock = new HttpMock();
        HttpMock.HttpStubbing stubbing;

        switch on endpointConfig.builder.method.name {
            when 'GET' {
                stubbing = httpMock.whenGetOn(path);
            }
            when 'POST' {
                stubbing = httpMock.whenPostOn(path);
            }
            when 'PUT' {
                stubbing = httpMock.whenPutOn(path);
            }
            when 'PATCH' {
                stubbing = httpMock.whenPatchOn(path);
            }
            when 'DELETE' {
                stubbing = httpMock.whenDeleteOn(path);
            }
        }

        stubbing.mock();

        return stubbing;
    }

    // Implementation

    @TestVisible
    private static LoggerLoader loggerLoader = new LoggerLoader();
    private static CurrentOrg currentOrg = new CurrentOrg();

    private enum LogScope {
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

        public Response dispatch(Callout.Endpoint endpoint, Object input) {
            CalloutApiConfig apiConfig = (CalloutApiConfig) endpoint.api().config();
            CalloutEndpointConfig endpointConfig = (CalloutEndpointConfig) endpoint.config();
            RequestParams params = (RequestParams) params(endpoint, input);

            new RequestBuilder().mergeWith(apiConfig?.builder).mergeWith(endpointConfig?.builder).mergeWith(params?.builder).applyTo(this.request);

            this.errorHandler.setLogScope(endpointConfig, apiConfig);
            this.errorHandler.setAreExceptionsMuted(endpointConfig, apiConfig);

            try {
                HttpResponse response = activeOrgMock(endpoint)?.respond() ?? sendRequest(endpoint);
                return toResponse(response, responseType(apiConfig, endpointConfig, response.getStatusCode()));
            } catch (CalloutException e) {
                return this.errorHandler.muteOrRethrow(e);
            } catch (ErrorResponseException e) {
                return this.errorHandler.muteOrRethrow(e);
            }
        }

        private Params params(Callout.Endpoint endpoint, Object input) {
            if (endpoint instanceof Parameterized) {
                return ((Parameterized) endpoint).params(input);
            }

            return Callout.Params().body(input);
        }

        private OrgMockResponse activeOrgMock(Callout.Endpoint endpoint) {
            if (currentOrg.orgType != OrgType.SCRATCH || Test.isRunningTest() || !(endpoint instanceof OrgMockable)) {
                return null;
            }

            for (OrgMock orgMock : ((OrgMockable) endpoint).orgMocks() ?? new List<OrgMock>()) {
                OrgMockResponse orgMockResponse = (OrgMockResponse) orgMock;
                if (orgMockResponse?.isDefault == true) {
                    return orgMockResponse;
                }
            }

            return null;
        }

        private HttpResponse sendRequest(Callout.Endpoint endpoint) {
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

        private System.Type responseType(CalloutApiConfig apiConfig, CalloutEndpointConfig endpointConfig, Integer statusCode) {
            if (endpointConfig.responseTypeByStatusCode.containsKey(statusCode)) {
                return endpointConfig.responseTypeByStatusCode.get(statusCode);
            }

            if (apiConfig.responseTypeByStatusCode.containsKey(statusCode)) {
                return apiConfig.responseTypeByStatusCode.get(statusCode);
            }

            if (isError(statusCode)) {
                return endpointConfig.errorResponseType ?? apiConfig.errorResponseType;
            }

            return endpointConfig.successResponseType;
        }

        private Response toResponse(HttpResponse response, System.Type responseType) {
            this.errorHandler.validate(response, responseType);

            return new CalloutResponse(response, responseType);
        }

        private Boolean isError(Integer statusCode) {
            return statusCode >= 400;
        }
    }

    private class ErrorHandler {
        private LogScope logScope;
        private Boolean areExceptionsMuted;

        public void setLogScope(CalloutEndpointConfig endpointConfig, CalloutApiConfig apiConfig) {
            this.logScope = endpointConfig.logScope ?? apiConfig.logScope ?? Callout.LogScope.ERRORS;
        }

        public void setAreExceptionsMuted(CalloutEndpointConfig endpointConfig, CalloutApiConfig apiConfig) {
            this.areExceptionsMuted = endpointConfig.areExceptionsMuted || apiConfig.areExceptionsMuted;
        }

        public Response muteOrRethrow(Exception error) {
            if (this.areExceptionsMuted) {
                return new CalloutResponse();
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
            return statusCode >= 400;
        }
    }

    global class ErrorResponseException extends Exception {
        private HttpResponse response;
        private Object error;

        global ErrorResponseException(HttpResponse response, Object error) {
            this.response = response;
            this.error = error;
            this.setMessage(this.messageOf(response));
        }

        global Integer statusCode() {
            return this.response?.getStatusCode();
        }

        global Object error() {
            return this.error;
        }

        global HttpResponse response() {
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

    private class CalloutApiConfig implements ApiConfig {
        private RequestBuilder builder = new RequestBuilder();
        private String description;
        private System.Type errorResponseType;
        private Map<Integer, System.Type> responseTypeByStatusCode = new Map<Integer, System.Type>();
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
            this.errorResponseType = type;
            return this;
        }

        public ApiConfig responseTypeForCode(Integer statusCode, System.Type type) {
            this.responseTypeByStatusCode.put(statusCode, type);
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

    private class CalloutEndpointConfig implements EndpointConfig {
        private RequestBuilder builder = new RequestBuilder();

        private String description;
        private System.Type successResponseType;
        private System.Type errorResponseType;
        private Map<Integer, System.Type> responseTypeByStatusCode = new Map<Integer, System.Type>();
        private System.Type requestType;
        private LogScope logScope;
        private Boolean areExceptionsMuted = false;

        public EndpointConfig description(String description) {
            this.description = description;
            return this;
        }

        public EndpointConfig timeout(Integer timeout) {
            this.builder.timeout.set(timeout);
            return this;
        }

        public EndpointConfig getOn(String path) {
            return methodOn('GET', path);
        }

        public EndpointConfig postOn(String path) {
            return methodOn('POST', path);
        }

        public EndpointConfig putOn(String path) {
            return methodOn('PUT', path);
        }

        public EndpointConfig patchOn(String path) {
            return methodOn('PATCH', path);
        }

        public EndpointConfig deleteOn(String path) {
            return methodOn('DELETE', path);
        }

        private EndpointConfig methodOn(String method, String path) {
            this.builder.method.set(method);
            this.builder.endpoint.path(path);
            return this;
        }

        public EndpointConfig header(String name, String value) {
            this.builder.headers.set(name, value);
            return this;
        }

        public EndpointConfig compressed() {
            this.builder.compression.set(true);
            return this;
        }

        public EndpointConfig clientCertificateName(String certificateName) {
            this.builder.clientCertificate.set(certificateName);
            return this;
        }

        public EndpointConfig successResponseType(System.Type type) {
            this.successResponseType = type;
            return this;
        }

        public EndpointConfig errorResponseType(System.Type type) {
            this.errorResponseType = type;
            return this;
        }

        public EndpointConfig responseTypeForCode(Integer statusCode, System.Type type) {
            this.responseTypeByStatusCode.put(statusCode, type);
            return this;
        }

        public EndpointConfig requestType(System.Type type) {
            this.requestType = type;
            return this;
        }

        public EndpointConfig logAll() {
            return logScope(Callout.LogScope.ALL);
        }

        public EndpointConfig logErrors() {
            return logScope(Callout.LogScope.ERRORS);
        }

        public EndpointConfig logNothing() {
            return logScope(Callout.LogScope.NOTHING);
        }

        private EndpointConfig logScope(LogScope scope) {
            this.logScope = scope;
            return this;
        }

        public EndpointConfig muteExceptions() {
            this.areExceptionsMuted = true;
            return this;
        }
    }

    private class RequestParams implements Params {
        private RequestBuilder builder = new RequestBuilder();

        public Params path(String name, Object value) {
            this.builder.endpoint.pathParam(name, value);
            return this;
        }

        public Params query(String name, Object value) {
            this.builder.endpoint.queryParam(name, value);
            return this;
        }

        public Params header(String name, String value) {
            this.builder.headers.set(name, value);
            return this;
        }

        public Params body(Object body) {
            this.builder.body.set(body == null || body instanceof String ? body : JSON.serialize(body));
            return this;
        }

        public Params bodyAsBlob(Blob body) {
            this.builder.body.set(body);
            return this;
        }

        public Params bodyDocument(Dom.Document body) {
            this.builder.body.set(body);
            return this;
        }

        public Params bodyAsForm(Map<String, Object> fields) {
            List<String> formFields = new List<String>();

            for (String name : (fields ?? new Map<String, Object>()).keySet()) {
                Object value = fields.get(name);

                if (value != null) {
                    formFields.add(urlEncode(name) + '=' + urlEncode(value));
                }
            }

            return body(String.join(formFields, '&'));
        }

        private String urlEncode(Object value) {
            String text = String.valueOf(value);

            if (value instanceof Date) {
                text = String.valueOf((Date) value);
            } else if (value instanceof Datetime) {
                text = ((Datetime) value).formatGmt('yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'');
            } else if (value instanceof Decimal) {
                text = ((Decimal) value).toPlainString();
            }

            return EncodingUtil.urlEncode(text, 'UTF-8');
        }
    }

    private interface RequestPart {
        void mergeWith(RequestPart part);
        void applyTo(HttpRequest request);
    }

    private class RequestBuilder {
        private List<System.Type> partTypes = new List<System.Type>{
            RequestEndpoint.class,
            RequestMethod.class,
            RequestHeaders.class,
            RequestBody.class,
            RequestTimeout.class,
            RequestCompression.class,
            RequestClientCertificate.class
        };
        private List<RequestPart> parts = new RequestPart[7];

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

    private class RequestEndpoint implements RequestPart {
        private String namedCredential;
        private String path;
        private Map<String, String> pathParams = new Map<String, String>();
        private Map<String, String> queryParams = new Map<String, String>();

        public void namedCredential(String name) {
            this.namedCredential = name;
        }

        public void path(String path) {
            this.path = path == null || path.startsWith('/') ? path : '/' + path;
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

    private class RequestMethod implements RequestPart {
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

    private class RequestHeaders implements RequestPart {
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

    private class RequestBody implements RequestPart {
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

    private class RequestTimeout implements RequestPart {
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

    private class RequestCompression implements RequestPart {
        private Boolean isCompressed = false;

        public void set(Boolean isCompressed) {
            this.isCompressed = isCompressed;
        }

        public void mergeWith(RequestPart part) {
            this.isCompressed = ((RequestCompression) part).isCompressed;
        }

        public void applyTo(HttpRequest request) {
            request.setCompressed(this.isCompressed);
        }
    }

    private class RequestClientCertificate implements RequestPart {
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

    private class OrgMockResponse implements OrgMock {
        private String name;
        private Boolean isDefault = false;
        private Exception exceptionToThrow;
        private HttpResponse mockedResponse = new HttpResponse();

        public OrgMockResponse(String name) {
            this.name = name;
            this.statusCodeOk();
        }

        public OrgMock statusCode(Integer statusCode) {
            this.mockedResponse.setStatusCode(statusCode);
            return this;
        }

        public OrgMock statusCodeOk() {
            return this.statusCode(200);
        }

        public OrgMock statusCodeCreated() {
            return this.statusCode(201);
        }

        public OrgMock statusCodeNotFound() {
            return this.statusCode(404);
        }

        public OrgMock statusCodeInternalServerError() {
            return this.statusCode(500);
        }

        public OrgMock body(Object body) {
            this.mockedResponse.setBody(body instanceof String ? (String) body : JSON.serialize(body));
            return this;
        }

        public OrgMock header(String name, String value) {
            this.mockedResponse.setHeader(name, value);
            return this;
        }

        public OrgMock throwsException(Exception error) {
            this.exceptionToThrow = error;
            return this;
        }

        public OrgMock asDefault() {
            this.isDefault = true;
            return this;
        }

        public HttpResponse respond() {
            if (this.exceptionToThrow != null) {
                throw this.exceptionToThrow;
            }

            return this.mockedResponse;
        }
    }

    private class CalloutResponse implements Response {
        private HttpResponse response;
        private System.Type responseType;

        public CalloutResponse() {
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
    }

    private class CalloutResult implements Result {
        private Exception error;
        private Endpoint endpoint;
        private HttpRequest request;
        private HttpResponse response;

        public CalloutResult(Endpoint endpoint) {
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

        public Endpoint endpoint() {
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
