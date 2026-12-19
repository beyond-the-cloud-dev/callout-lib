/**
 * Copyright (c) 2027 Beyond The Cloud Sp. z o.o. (BeyondTheCloud.Dev)
 * Licensed under the MIT License (https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/LICENSE)
 *
 * v0.1.0
 **/
public abstract without sharing class Callout implements Callable {
    public static ApiConfig ApiConfig {
        get {
            return new CalloutApiConfig();
        }
    }

    public static EndpointConfig EndpointConfig {
        get {
            return new CalloutEndpointConfig();
        }
    }

    public static Params Params {
        get {
            return new RequestParams();
        }
    }

    public static OrgMock OrgMock {
        get {
            return new OrgMockResponse();
        }
    }

    private interface Callable {
        Response send(Callout.Endpoint endpoint);
        Response send(Callout.Endpoint endpoint, Object input);
        HttpMock.HttpStubbing mock(System.Type endpointType);
    }

    public interface Api {
        ApiConfig config();
    }

    public interface Endpoint {
        Api api();
        EndpointConfig config();
    }

    public interface Parameterized {
        Params params(Object input);
    }

    public interface ApiConfig {
        ApiConfig namedCredential(String name);
        ApiConfig description(String text);
        ApiConfig timeout(Integer timeout);
        ApiConfig header(String name, String value);
        ApiConfig errorResponseType(System.Type type);
        ApiConfig logAll();
        ApiConfig logErrors();
        ApiConfig logNothing();
        ApiConfig muteExceptions();
    }

    public interface EndpointConfig {
        EndpointConfig getOn(String path);
        EndpointConfig postOn(String path);
        EndpointConfig putOn(String path);
        EndpointConfig patchOn(String path);
        EndpointConfig deleteOn(String path);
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

    public interface Params {
        Params path(String name, Object value);
        Params query(String name, Object value);
        Params header(String name, String value);
        Params body(Object body);
        Params bodyAsBlob(Blob body);
        Params bodyDocument(Dom.Document body);
        Params bodyAsForm(Map<String, Object> fields);
    }

    public interface Response {
        Object body();
        Map<String, Object> bodyAsMap();
        Blob bodyAsBlob();
        HttpResponse httpResponse();
    }

    public interface Logger {
        void log(Result result);
    }

    public interface Result {
        Endpoint endpoint();
        HttpRequest request();
        HttpResponse response();
        Exception exception();
    }

    public interface OrgMockable {
        List<OrgMock> orgMocks();
    }

    public interface OrgMock {
        OrgMock statusCode(Integer statusCode);
        OrgMock statusCodeOk();
        OrgMock statusCodeCreated();
        OrgMock statusCodeNotFound();
        OrgMock statusCodeInternalServerError();
        OrgMock body(Object body);
        OrgMock name(String name);
        OrgMock header(String name, String value);
        OrgMock throwsException(Exception error);
        OrgMock asDefault();
    }

    public static Response send(Callout.Endpoint endpoint) {
        return send(endpoint, null);
    }

    public static Response send(Callout.Endpoint endpoint, Object input) {
        return new Dispatcher().dispatch(endpoint, input);
    }

    @TestVisible
    private static HttpMock.HttpStubbing mock(System.Type endpointType) {
        CalloutEndpointConfig endpointConfig = (CalloutEndpointConfig) ((Endpoint) endpointType.newInstance()).config();
        HttpMock.HttpStubbing stubbing = whenMethodOn(endpointConfig.method, endpointConfig.path.substringBefore('{'));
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
        private LogScope logScope;
        private Boolean areExceptionsMuted;

        public Response dispatch(Callout.Endpoint endpoint, Object input) {
            CalloutApiConfig apiConfig = (CalloutApiConfig) endpoint.api().config();
            CalloutEndpointConfig endpointConfig = (CalloutEndpointConfig) endpoint.config();
            RequestParams params = toParams(endpoint, input);

            setEndpoint(apiConfig, endpointConfig, params);
            setMethod(endpointConfig);
            setBody(params);
            setHeaders(apiConfig, endpointConfig, params);
            setTimeout(apiConfig, endpointConfig);
            setCompressed(endpointConfig);
            setClientCertificateName(endpointConfig);

            this.logScope = endpointConfig.logScope ?? apiConfig.logScope ?? Callout.LogScope.ERRORS;
            this.areExceptionsMuted = endpointConfig.areExceptionsMuted || apiConfig.areExceptionsMuted;

            try {
                HttpResponse response = activeOrgMock(endpoint)?.respond() ?? sendRequest(endpoint);
                return toResponse(response, responseType(apiConfig, endpointConfig, response.getStatusCode()));
            } catch (CalloutException e) {
                return muteOrRethrow(e);
            } catch (ErrorResponseException e) {
                return muteOrRethrow(e);
            }
        }

        private Response muteOrRethrow(Exception error) {
            if (this.areExceptionsMuted) {
                return new CalloutResponse();
            }

            throw error;
        }

        private RequestParams toParams(Callout.Endpoint endpoint, Object input) {
            if (endpoint instanceof Parameterized) {
                return (RequestParams) (((Parameterized) endpoint).params(input) ?? Callout.Params);
            }

            return (RequestParams) Callout.Params.body(input);
        }

        private void setEndpoint(CalloutApiConfig apiConfig, CalloutEndpointConfig endpointConfig, RequestParams params) {
            String resolvedPath = resolvedPath(endpointConfig, params);
            this.request.setEndpoint('callout:' + apiConfig.namedCredential + resolvedPath + queryString(resolvedPath, params));
        }

        private String resolvedPath(CalloutEndpointConfig endpointConfig, RequestParams params) {
            if (endpointConfig.path == null) {
                throw new IllegalArgumentException('Missing method and path in the endpoint config. Call getOn(), postOn(), putOn(), patchOn() or deleteOn().');
            }

            String path = endpointConfig.path;

            for (String name : params.pathParams.keySet()) {
                String placeholder = '{' + name + '}';

                if (path.contains(placeholder)) {
                    path = path.replace(placeholder, encodedPathValue(endpointConfig, name, params.pathParams.get(name)));
                }
            }

            if (path.contains('{')) {
                throw new IllegalArgumentException('Missing value for the path placeholder {' + path.substringBetween('{', '}') + '} in ' + endpointConfig.path + '.');
            }

            return path;
        }

        private String encodedPathValue(CalloutEndpointConfig endpointConfig, String name, Object value) {
            String text = toText(value);

            if (String.isBlank(text) || text == '.' || text == '..') {
                throw new IllegalArgumentException('Invalid value "' + text + '" for the path placeholder {' + name + '} in ' + endpointConfig.path + '.');
            }

            return urlEncode(text).replace('+', '%20');
        }

        private String queryString(String path, RequestParams params) {
            List<String> queryParts = new List<String>();

            for (String name : params.queryParams.keySet()) {
                queryParts.add(urlEncode(name) + '=' + urlEncode(params.queryParams.get(name)));
            }

            if (queryParts.isEmpty()) {
                return '';
            }

            return (path.contains('?') ? '&' : '?') + String.join(queryParts, '&');
        }

        private String urlEncode(Object value) {
            return EncodingUtil.urlEncode(toText(value), 'UTF-8');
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

        private void setMethod(CalloutEndpointConfig endpointConfig) {
            this.request.setMethod(endpointConfig.method);
        }

        private void setBody(RequestParams params) {
            Object body = params.body;

            if (body instanceof Blob) {
                this.request.setBodyAsBlob((Blob) body);
            } else if (body instanceof Dom.Document) {
                this.request.setBodyDocument((Dom.Document) body);
            } else if (body != null) {
                this.request.setBody((String) body);
            }
        }

        private void setHeaders(CalloutApiConfig apiConfig, CalloutEndpointConfig endpointConfig, RequestParams params) {
            Map<String, String> headers = new Map<String, String>();

            putHeaders(headers, apiConfig.headers);
            putHeaders(headers, endpointConfig.headers);
            putHeaders(headers, params.headers);

            for (String name : headers.keySet()) {
                this.request.setHeader(name, headers.get(name));
            }
        }

        private void putHeaders(Map<String, String> headers, Map<String, String> newHeaders) {
            for (String name : newHeaders.keySet()) {
                putHeader(headers, name, newHeaders.get(name));
            }
        }

        private void putHeader(Map<String, String> headers, String name, String value) {
            if (value == null) {
                return;
            }

            for (String existingName : new Set<String>(headers.keySet())) {
                if (existingName.equalsIgnoreCase(name)) {
                    headers.remove(existingName);
                }
            }

            headers.put(name, value);
        }

        private void setTimeout(CalloutApiConfig apiConfig, CalloutEndpointConfig endpointConfig) {
            Integer timeout = endpointConfig.timeout ?? apiConfig.timeout;

            if (timeout != null) {
                this.request.setTimeout(timeout);
            }
        }

        private void setCompressed(CalloutEndpointConfig endpointConfig) {
            this.request.setCompressed(endpointConfig.isCompressed);
        }

        private void setClientCertificateName(CalloutEndpointConfig endpointConfig) {
            if (endpointConfig.clientCertificateName != null) {
                this.request.setClientCertificateName(endpointConfig.clientCertificateName);
            }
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
                log(new CalloutResult(endpoint).request(this.request).exception(e));
                throw e;
            }

            log(new CalloutResult(endpoint).request(this.request).response(response));

            return response;
        }

        private void log(CalloutResult result) {
            if (shouldLog(result)) {
                loggerLoader.logger?.log(result);
            }
        }

        private Boolean shouldLog(CalloutResult result) {
            Boolean isFailure = result.exception() != null || isError(result.response().getStatusCode());
            return this.logScope == Callout.LogScope.ALL || (this.logScope == Callout.LogScope.ERRORS && isFailure);
        }

        private System.Type responseType(CalloutApiConfig apiConfig, CalloutEndpointConfig endpointConfig, Integer statusCode) {
            if (endpointConfig.responseTypeByStatusCode.containsKey(statusCode)) {
                return endpointConfig.responseTypeByStatusCode.get(statusCode);
            }

            if (isError(statusCode)) {
                return endpointConfig.errorResponseType ?? apiConfig.errorResponseType;
            }

            return endpointConfig.successResponseType;
        }

        private Response toResponse(HttpResponse response, System.Type responseType) {
            if (isError(response.getStatusCode())) {
                throw new ErrorResponseException(response, deserializeError(response, responseType));
            }

            return new CalloutResponse(response, responseType);
        }

        private Object deserializeError(HttpResponse response, System.Type responseType) {
            try {
                return new CalloutResponse(response, responseType).body();
            } catch (JSONException e) {
                return null;
            }
        }

        private Boolean isError(Integer statusCode) {
            return statusCode >= 400;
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
            return String.isBlank(response.getBody()) ? statusCodeText : statusCodeText + ': ' + response.getBody().abbreviate(MAX_BODY_LENGTH_IN_ERROR_MESSAGE);
        }
    }

    private class CurrentOrg {
        public OrgType orgType;

        public CurrentOrg() {
            this.setOrgType(this.queryOrganization());
        }

        private void setOrgType(Organization organization) {
            if (organization.IsSandbox && organization.TrialExpirationDate != null) {
                this.orgType = Callout.OrgType.SCRATCH;
            } else if (organization.IsSandbox) {
                this.orgType = Callout.OrgType.SANDBOX;
            } else {
                this.orgType = Callout.OrgType.PRODUCTION;
            }
        }

        private Organization queryOrganization() {
            return [SELECT IsSandbox, TrialExpirationDate FROM Organization LIMIT 1];
        }
    }

    @TestVisible
    private class LoggerLoader {
        public Logger logger;

        public LoggerLoader() {
            this.setLogger(this.queryImplementors());
        }

        private void setLogger(List<ApexTypeImplementor> implementors) {
            if (implementors.isEmpty()) {
                return;
            }

            this.logger = (Callout.Logger) Type.forName(implementors[0].ClassNamespacePrefix, implementors[0].ClassName).newInstance();
        }

        private List<ApexTypeImplementor> queryImplementors() {
            String className = Callout.class.getName(); // 'Callout' or 'btcdev.Callout' when namespaced
            String namespacePrefix = className.contains('.') ? className.substringBefore('.') : null;

            return [
                SELECT ClassName, ClassNamespacePrefix
                FROM ApexTypeImplementor
                WHERE InterfaceName = 'Callout.Logger' AND InterfaceNamespacePrefix = :namespacePrefix AND IsConcrete = TRUE
                WITH SYSTEM_MODE
                LIMIT 1
            ];
        }
    }

    private static HttpMock.HttpStubbing whenMethodOn(String method, String path) {
        HttpMock httpMock = new HttpMock();

        switch on method {
            when 'POST' {
                return httpMock.whenPostOn(path);
            }
            when 'PUT' {
                return httpMock.whenPutOn(path);
            }
            when 'PATCH' {
                return httpMock.whenPatchOn(path);
            }
            when 'DELETE' {
                return httpMock.whenDeleteOn(path);
            }
            when else {
                return httpMock.whenGetOn(path);
            }
        }
    }

    private class CalloutApiConfig implements ApiConfig {
        private String namedCredential;
        private String description;
        private Integer timeout;
        private Map<String, String> headers = new Map<String, String>();
        private System.Type errorResponseType;
        private LogScope logScope;
        private Boolean areExceptionsMuted = false;

        public ApiConfig namedCredential(String name) {
            this.namedCredential = name;
            return this;
        }

        public ApiConfig description(String text) {
            this.description = text;
            return this;
        }

        public ApiConfig timeout(Integer timeout) {
            this.timeout = timeout;
            return this;
        }

        public ApiConfig header(String name, String value) {
            putHeader(this.headers, name, value);
            return this;
        }

        private void putHeader(Map<String, String> headers, String name, String value) {
            if (value == null) {
                return;
            }

            for (String existingName : new Set<String>(headers.keySet())) {
                if (existingName.equalsIgnoreCase(name)) {
                    headers.remove(existingName);
                }
            }

            headers.put(name, value);
        }

        public ApiConfig errorResponseType(System.Type type) {
            this.errorResponseType = type;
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
        private String path;
        private String method;
        private String description;
        private String clientCertificateName;
        private Integer timeout;
        private Boolean isCompressed = false;
        private Map<String, String> headers = new Map<String, String>();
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
            this.timeout = timeout;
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
            this.method = method;
            this.path = path == null || path.startsWith('/') ? path : '/' + path;
            return this;
        }

        public EndpointConfig header(String name, String value) {
            putHeader(this.headers, name, value);
            return this;
        }

        private void putHeader(Map<String, String> headers, String name, String value) {
            if (value == null) {
                return;
            }

            for (String existingName : new Set<String>(headers.keySet())) {
                if (existingName.equalsIgnoreCase(name)) {
                    headers.remove(existingName);
                }
            }

            headers.put(name, value);
        }

        public EndpointConfig compressed() {
            this.isCompressed = true;
            return this;
        }

        public EndpointConfig clientCertificateName(String certificateName) {
            this.clientCertificateName = certificateName;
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
        private Map<String, Object> pathParams = new Map<String, Object>();
        private Map<String, Object> queryParams = new Map<String, Object>();
        private Map<String, String> headers = new Map<String, String>();
        private Object body;

        public Params path(String name, Object value) {
            if (value != null) {
                this.pathParams.put(name, value);
            }
            return this;
        }

        public Params query(String name, Object value) {
            if (value != null) {
                this.queryParams.put(name, value);
            }
            return this;
        }

        public Params header(String name, String value) {
            putHeader(this.headers, name, value);
            return this;
        }

        private void putHeader(Map<String, String> headers, String name, String value) {
            if (value == null) {
                return;
            }

            for (String existingName : new Set<String>(headers.keySet())) {
                if (existingName.equalsIgnoreCase(name)) {
                    headers.remove(existingName);
                }
            }

            headers.put(name, value);
        }

        public Params body(Object body) {
            this.body = body == null || body instanceof String ? body : JSON.serialize(body);
            return this;
        }

        public Params bodyAsBlob(Blob body) {
            this.body = body;
            return this;
        }

        public Params bodyDocument(Dom.Document body) {
            this.body = body;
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
            return EncodingUtil.urlEncode(toText(value), 'UTF-8');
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

    private class OrgMockResponse implements OrgMock {
        private String name;
        private HttpResponse mockedResponse = new HttpResponse();
        private Exception exceptionToThrow;
        private Boolean isDefault = false;

        public OrgMockResponse() {
            this.statusCodeOk();
        }

        public OrgMock name(String name) {
            this.name = name;
            return this;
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
            return deserialize(this.response?.getBody(), this.responseType);
        }

        private Object deserialize(String body, System.Type responseType) {
            if (String.isBlank(body) || responseType == null) {
                return null;
            }

            final Set<System.Type> UNTYPED_RESPONSE_TYPES = new Set<System.Type>{ Map<String, Object>.class, List<Object>.class, Object.class };

            if (UNTYPED_RESPONSE_TYPES.contains(responseType)) {
                return JSON.deserializeUntyped(body);
            }

            return JSON.deserialize(body, responseType);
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
