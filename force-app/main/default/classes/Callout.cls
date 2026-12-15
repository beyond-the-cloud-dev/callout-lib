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

    private static CurrentOrg currentOrg = new CurrentOrg();
    private static LoggerLoader loggerLoader = new LoggerLoader();

    private enum OrgType {
        SCRATCH,
        SANDBOX,
        PRODUCTION
    }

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

            return JSON.deserialize(response.getBody(), endpointConfig.responseType);
        }

        private RequestParams toParams(Callout.Endpoint endpoint, Object input) {
            if (endpoint instanceof Parameterized) {
                return (RequestParams) ((Parameterized) endpoint).params(input);
            }

            return (RequestParams) Callout.Params.body(input);
        }

        private void setEndpoint(CalloutApiConfig apiConfig, CalloutEndpointConfig endpointConfig, RequestParams params) {
            this.request.setEndpoint('callout:' + apiConfig.namedCredential + path(endpointConfig, params) + queryString(params));
        }

        private String path(CalloutEndpointConfig endpointConfig, RequestParams params) {
            String path = endpointConfig.path;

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
            Object body = params.body;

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
            setHeaders(params.headers);
        }

        private void setHeaders(Map<String, String> headers) {
            for (String name : headers.keySet()) {
                this.request.setHeader(name, headers.get(name));
            }
        }

        private void setTimeout(CalloutEndpointConfig endpointConfig) {
            if (endpointConfig.timeout != null) {
                this.request.setTimeout(endpointConfig.timeout);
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

        private HttpResponse sendRequest(Callout.Endpoint endpoint) {
            HttpResponse response;

            try {
                response = new Http().send(this.request);
            } catch (Exception e) {
                loggerLoader.logger?.log(new CalloutResult(endpoint).request(this.request).exception(e));
                throw e;
            }

            if (response.getStatusCode() >= 400) {
                loggerLoader.logger?.log(new CalloutResult(endpoint).request(this.request).response(response));
            }

            return response;
        }
    }

    private static OrgMockResponse activeOrgMock(Endpoint endpoint) {
        if (currentOrg.orgType != OrgType.SCRATCH || Test.isRunningTest() || !(endpoint instanceof OrgMockable)) {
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

    private class CurrentOrg {
        public OrgType orgType {
            get {
                if (orgType == null) {
                    this.setOrgType(this.queryOrganization());
                }
                return orgType;
            }
            private set;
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

    private class LoggerLoader {
        public Logger logger {
            get {
                if (logger == null) {
                    this.setLogger(this.queryImplementors());
                }
                return logger;
            }
            private set;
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

    public class Mock { // unit tests only, HttpMock is a test class
        public HttpMock.HttpStubbing when(System.Type endpointType) {
            Endpoint endpoint = (Endpoint) endpointType.newInstance();
            CalloutEndpointConfig endpointConfig = (CalloutEndpointConfig) endpoint.config();
            String path = endpointConfig.path.substringBefore('{'); // HttpMock matches by contains, so /posts/{postId} becomes /posts/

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

    private class CalloutEndpointConfig implements EndpointConfig {
        private Integer timeout;
        private Boolean isCompressed = false;
        private String path;
        private String method;
        private String description;
        private String clientCertificateName;
        private Map<String, String> headers = new Map<String, String>();
        private System.Type responseType;
        private System.Type requestType;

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
            this.path = path;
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
            this.clientCertificateName = certificateName;
            return this;
        }

        public EndpointConfig responseType(System.Type type) {
            this.responseType = type;
            return this;
        }

        public EndpointConfig requestType(System.Type type) {
            this.requestType = type;
            return this;
        }
    }

    private class RequestParams implements Params {
        private Map<String, Object> pathParams = new Map<String, Object>();
        private Map<String, Object> queryParams = new Map<String, Object>();
        private Map<String, String> headers = new Map<String, String>();
        private Object body;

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
    }

    private class OrgMockResponse implements OrgMock {
        private String name;
        private Integer statusCode = 200;
        private Object body;
        private Map<String, String> headers = new Map<String, String>();
        private Exception error;
        private Boolean isDefault = false;

        public OrgMock name(String name) {
            this.name = name;
            return this;
        }

        public OrgMock statusCode(Integer statusCode) {
            this.statusCode = statusCode;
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
            this.body = body;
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

            response.setStatusCode(this.statusCode);

            if (this.body != null) {
                response.setBody(this.body instanceof String ? (String) this.body : JSON.serialize(this.body));
            }

            for (String headerName : this.headers.keySet()) {
                response.setHeader(headerName, this.headers.get(headerName));
            }

            return response;
        }
    }

    private class CalloutApiConfig implements ApiConfig {
        private String namedCredential;
        private String description;
        private Integer timeout;
        private Map<String, String> headers = new Map<String, String>();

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
            this.headers.put(name, value);
            return this;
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
