/**
 * Copyright (c) 2027 Beyond The Cloud Sp. z o.o. (BeyondTheCloud.Dev)
 * Licensed under the MIT License (https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/LICENSE)
 *
 * v0.1.0
 **/
public abstract without sharing class Callout {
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

    public static Mock Mock {
        get {
            return new Mock();
        }
    }

    public static OrgMock OrgMock {
        get {
            return new OrgMockResponse();
        }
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
        EndpointConfig responseType(System.Type type);
        EndpointConfig requestType(System.Type type);
    }

    public interface Params {
        Params path(String name, Object value);
        Params query(String name, Object value);
        Params header(String name, String value);
        Params body(Object body);
        Params bodyAsBlob(Blob body);
        Params bodyDocument(Dom.Document body);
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

    public static Object send(Callout.Endpoint endpoint) {
        return send(endpoint, null);
    }

    public static Object send(Callout.Endpoint endpoint, Object input) {
        return new Dispatcher().dispatch(endpoint, input);
    }

    // Implementation

    private class Dispatcher {
        private HttpRequest request = new HttpRequest();

        public Object dispatch(Callout.Endpoint endpoint, Object input) {
            CalloutApiConfig apiConfig = (CalloutApiConfig) endpoint.api().config();
            CalloutEndpointConfig endpointConfig = (CalloutEndpointConfig) endpoint.config();
            RequestParams params = toParams(endpoint, input);

            setEndpoint(apiConfig, endpointConfig, params);
            setMethod(endpointConfig);
            setBody(params);
            setHeaders(endpointConfig, params);
            setTimeout(endpointConfig);
            setCompressed(endpointConfig);
            setClientCertificateName(endpointConfig);

            HttpResponse response = activeOrgMock(endpoint)?.respond() ?? sendRequest(endpoint);

            return JSON.deserialize(response.getBody(), endpointConfig.responseTypeValue);
        }

        private RequestParams toParams(Callout.Endpoint endpoint, Object input) {
            if (endpoint instanceof Parameterized) {
                return (RequestParams) ((Parameterized) endpoint).params(input);
            }

            return (RequestParams) Callout.Params.body(input);
        }

        private void setEndpoint(CalloutApiConfig apiConfig, CalloutEndpointConfig endpointConfig, RequestParams params) {
            this.request.setEndpoint('callout:' + apiConfig.namedCredentialValue + path(endpointConfig, params) + queryString(params));
        }

        private String path(CalloutEndpointConfig endpointConfig, RequestParams params) {
            String path = endpointConfig.pathValue;

            for (String name : params.pathParams.keySet()) {
                path = path.replace('{' + name + '}', urlEncode(params.pathParams.get(name)));
            }

            return path;
        }

        private String queryString(RequestParams params) {
            List<String> queryParts = new List<String>();

            for (String name : params.queryParams.keySet()) {
                queryParts.add(name + '=' + urlEncode(params.queryParams.get(name)));
            }

            return queryParts.isEmpty() ? '' : '?' + String.join(queryParts, '&');
        }

        private String urlEncode(Object value) {
            return EncodingUtil.urlEncode(String.valueOf(value), 'UTF-8');
        }

        private void setMethod(CalloutEndpointConfig endpointConfig) {
            this.request.setMethod(endpointConfig.method);
        }

        private void setBody(RequestParams params) {
            Object body = params.bodyValue;

            if (body instanceof Blob) {
                this.request.setBodyAsBlob((Blob) body);
            } else if (body instanceof Dom.Document) {
                this.request.setBodyDocument((Dom.Document) body);
            } else if (body != null) {
                this.request.setBody((String) body);
            }
        }

        private void setHeaders(CalloutEndpointConfig endpointConfig, RequestParams params) {
            setHeaders(endpointConfig.headers);
            setHeaders(params.headers); // last, so a per-call header replaces the endpoint header of the same name
        }

        private void setHeaders(Map<String, String> headers) {
            for (String name : headers.keySet()) {
                this.request.setHeader(name, headers.get(name));
            }
        }

        private void setTimeout(CalloutEndpointConfig endpointConfig) {
            if (endpointConfig.timeoutValue != null) {
                this.request.setTimeout(endpointConfig.timeoutValue);
            }
        }

        private void setCompressed(CalloutEndpointConfig endpointConfig) {
            this.request.setCompressed(endpointConfig.isCompressed);
        }

        private void setClientCertificateName(CalloutEndpointConfig endpointConfig) {
            if (endpointConfig.clientCertificateNameValue != null) {
                this.request.setClientCertificateName(endpointConfig.clientCertificateNameValue);
            }
        }

        private HttpResponse sendRequest(Callout.Endpoint endpoint) {
            HttpResponse response;

            try {
                response = new Http().send(this.request);
            } catch (Exception e) {
                log(new CalloutResult(endpoint).request(this.request).exception(e));
                throw e;
            }

            if (response.getStatusCode() >= 400) {
                log(new CalloutResult(endpoint).request(this.request).response(response));
            }

            return response;
        }
    }

    private static OrgMockResponse activeOrgMock(Endpoint endpoint) {
        if (!isScratchOrg || Test.isRunningTest() || !(endpoint instanceof OrgMockable)) {
            return null;
        }
        for (OrgMock orgMock : ((OrgMockable) endpoint).orgMocks()) {
            OrgMockResponse orgMockResponse = (OrgMockResponse) orgMock;
            if (orgMockResponse.isDefault) {
                return orgMockResponse;
            }
        }
        return null;
    }

    private static Boolean isScratchOrg {
        get {
            if (isScratchOrg == null) {
                Organization org = [SELECT IsSandbox, TrialExpirationDate FROM Organization LIMIT 1];
                isScratchOrg = org.IsSandbox && org.TrialExpirationDate != null;
            }
            return isScratchOrg;
        }
        set;
    }

    private static void log(Result result) {
        calloutLogger?.log(result);
    }

    private static Boolean isLoggerInitialized = false;

    private static Logger calloutLogger {
        get {
            if (!isLoggerInitialized) {
                String className = Callout.class.getName(); // 'Callout' or 'btcdev.Callout' when namespaced
                String namespacePrefix = className.contains('.') ? className.substringBefore('.') : null;

                List<ApexTypeImplementor> implementors = [
                    SELECT ClassName, ClassNamespacePrefix
                    FROM ApexTypeImplementor
                    WHERE InterfaceName = 'Callout.Logger' AND InterfaceNamespacePrefix = :namespacePrefix AND IsConcrete = TRUE
                    WITH SYSTEM_MODE
                    LIMIT 1
                ];

                if (!implementors.isEmpty()) {
                    Object loggerInstance = Type.forName(implementors[0].ClassNamespacePrefix, implementors[0].ClassName)?.newInstance();
                    calloutLogger = loggerInstance instanceof Logger ? (Logger) loggerInstance : null;
                }

                isLoggerInitialized = true;
            }
            return calloutLogger;
        }
        set;
    }

    public class Mock { // unit tests only, HttpMock is a test class
        public HttpMock.HttpStubbing when(System.Type endpointType) {
            Endpoint endpoint = (Endpoint) endpointType.newInstance();
            CalloutEndpointConfig endpointConfig = (CalloutEndpointConfig) endpoint.config();
            String path = endpointConfig.pathValue.substringBefore('{'); // HttpMock matches by contains, so /posts/{postId} becomes /posts/

            HttpMock mock = new HttpMock();
            switch on endpointConfig.method {
                when 'POST' {
                    return mock.whenPostOn(path);
                }
                when 'PUT' {
                    return mock.whenPutOn(path);
                }
                when 'PATCH' {
                    return mock.whenPatchOn(path);
                }
                when 'DELETE' {
                    return mock.whenDeleteOn(path);
                }
                when else {
                    return mock.whenGetOn(path);
                }
            }
        }
    }

    // implementation

    private class CalloutEndpointConfig implements EndpointConfig {
        private String descriptionValue;
        private Integer timeoutValue;
        private String pathValue;
        private String method;
        private Map<String, String> headers = new Map<String, String>();
        private Boolean isCompressed = false;
        private String clientCertificateNameValue;
        private System.Type responseTypeValue;
        private System.Type requestTypeValue;

        public EndpointConfig description(String description) {
            this.descriptionValue = description;
            return this;
        }

        public EndpointConfig timeout(Integer timeout) {
            this.timeoutValue = timeout;
            return this;
        }

        public EndpointConfig getOn(String path) {
            this.pathValue = path;
            this.method = 'GET';
            return this;
        }

        public EndpointConfig postOn(String path) {
            this.pathValue = path;
            this.method = 'POST';
            return this;
        }

        public EndpointConfig putOn(String path) {
            this.pathValue = path;
            this.method = 'PUT';
            return this;
        }

        public EndpointConfig patchOn(String path) {
            this.pathValue = path;
            this.method = 'PATCH';
            return this;
        }

        public EndpointConfig deleteOn(String path) {
            this.pathValue = path;
            this.method = 'DELETE';
            return this;
        }

        public EndpointConfig header(String name, String value) {
            this.headers.put(name, value);
            return this;
        }

        public EndpointConfig compressed() {
            this.isCompressed = true;
            return this;
        }

        public EndpointConfig clientCertificateName(String certificateName) {
            this.clientCertificateNameValue = certificateName;
            return this;
        }

        public EndpointConfig responseType(System.Type type) {
            this.responseTypeValue = type;
            return this;
        }

        public EndpointConfig requestType(System.Type type) {
            this.requestTypeValue = type;
            return this;
        }
    }

    private class RequestParams implements Params {
        private Map<String, Object> pathParams = new Map<String, Object>();
        private Map<String, Object> queryParams = new Map<String, Object>();
        private Map<String, String> headers = new Map<String, String>();
        private Object bodyValue;

        public Params path(String name, Object value) {
            this.pathParams.put(name, value);
            return this;
        }

        public Params query(String name, Object value) {
            if (value != null) {
                this.queryParams.put(name, value);
            }
            return this;
        }

        public Params header(String name, String value) {
            if (value != null) {
                this.headers.put(name, value);
            }
            return this;
        }

        public Params body(Object body) {
            this.bodyValue = body == null || body instanceof String ? body : JSON.serialize(body);
            return this;
        }

        public Params bodyAsBlob(Blob body) {
            this.bodyValue = body;
            return this;
        }

        public Params bodyDocument(Dom.Document body) {
            this.bodyValue = body;
            return this;
        }
    }

    private class OrgMockResponse implements OrgMock {
        private String name;
        private Integer statusCodeValue = 200;
        private Object bodyValue;
        private Map<String, String> headers = new Map<String, String>();
        private Exception error;
        private Boolean isDefault = false;

        public OrgMock name(String name) {
            this.name = name;
            return this;
        }

        public OrgMock statusCode(Integer statusCode) {
            this.statusCodeValue = statusCode;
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
            this.bodyValue = body;
            return this;
        }

        public OrgMock header(String name, String value) {
            this.headers.put(name, value);
            return this;
        }

        public OrgMock throwsException(Exception error) {
            this.error = error;
            return this;
        }

        public OrgMock asDefault() {
            this.isDefault = true;
            return this;
        }

        public HttpResponse respond() {
            if (this.error != null) {
                throw this.error;
            }

            HttpResponse response = new HttpResponse();
            response.setStatusCode(this.statusCodeValue);
            if (this.bodyValue != null) {
                response.setBody(this.bodyValue instanceof String ? (String) this.bodyValue : JSON.serialize(this.bodyValue));
            }
            for (String headerName : this.headers.keySet()) {
                response.setHeader(headerName, this.headers.get(headerName));
            }
            return response;
        }
    }

    private class CalloutApiConfig implements ApiConfig {
        private String namedCredentialValue;
        private String descriptionValue;
        private Integer timeoutValue;
        private Map<String, String> headers = new Map<String, String>();

        public ApiConfig namedCredential(String name) {
            this.namedCredentialValue = name;
            return this;
        }

        public ApiConfig description(String text) {
            this.descriptionValue = text;
            return this;
        }

        public ApiConfig timeout(Integer timeout) {
            this.timeoutValue = timeout;
            return this;
        }

        public ApiConfig header(String name, String value) {
            this.headers.put(name, value);
            return this;
        }
    }

    private class CalloutResult implements Result {
        private Exception error;
        private Endpoint endpointValue;
        private HttpRequest requestValue;
        private HttpResponse responseValue;

        public CalloutResult(Endpoint endpoint) {
            this.endpointValue = endpoint;
        }

        public CalloutResult request(HttpRequest request) {
            this.requestValue = request;
            return this;
        }

        public CalloutResult response(HttpResponse response) {
            this.responseValue = response;
            return this;
        }

        public CalloutResult exception(Exception error) {
            this.error = error;
            return this;
        }

        public Endpoint endpoint() {
            return this.endpointValue;
        }

        public HttpRequest request() {
            return this.requestValue;
        }

        public HttpResponse response() {
            return this.responseValue;
        }

        public Exception exception() {
            return this.error;
        }
    }
}
