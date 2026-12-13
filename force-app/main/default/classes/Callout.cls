/**
 * Copyright (c) 2027 Beyond The Cloud Sp. z o.o. (BeyondTheCloud.Dev)
 * Licensed under the MIT License (https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/LICENSE)
 *
 * v0.1.0
 **/
public abstract without sharing class Callout {
    public interface Item {
        Config config(); // maybe optional? maybe another interface?
        Orchestrator partOfOrchestrator(); // required
    }

    public interface Orchestrator {
        Settings settings(); // required
    }

    public interface RequestAdapter { // optional, without it the input is the body
        Params adapt(Object input);
    }

    public interface OrgMockable { // optional, the scenario marked asDefault() answers in scratch orgs
        List<OrgMock> orgMocks();
    }

    public interface OrgMock {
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

    public interface Config { // TODO rename it        
        Config getOn(String path);
        Config postOn(String path);
        Config putOn(String path);
        Config patchOn(String path);
        Config deleteOn(String path);

        Config description(String description);
        Config timeout(Integer timeout);
        Config header(String name, String value);
        Config compressed();
        Config clientCertificateName(String certificateName);

        Config responseType(System.Type type);
        Config requestType(System.Type type);
    }
    
    public interface Params {
        Params path(String name, Object value);
        Params query(String name, Object value);
        Params body(Object body);
    }

    public interface Settings { // system level settings TODO rename it // maybe config and settings should be the same?
        Settings description(String text);
        Settings timeout(Integer timeout);
        Settings header(String name, String value);
    }

    public interface Logger { // optional, found automatically: the first top-level class that implements it gets every failed callout
        void log(Result result); // no DML here: the next callout in the same transaction would fail with "You have uncommitted work pending"
    }

    public interface Result {
        Item item();
        HttpRequest request();
        HttpResponse response(); // null when the callout threw
        Exception exception(); // null unless the callout threw
    }

    public static Config Config {
        get {
            return new PathConfig();
        }
    }

    public static Settings namedCredential(String name) { 
        return new OrchestratorSettings(name);
    }

    public static Params params() {
        return new RequestParams();
    }

    public static OrgMock orgMock(String name) {
        return new OrgMockResponse(name);
    }

    public static Mock Mock {
        get {
            return new Mock();
        }
    }

    public static Object send(Item item) {
        return send(item, null);
    }

    public static Object send(Item item, Object input) { // it shoudn't be public
        HttpRequest request = new HttpRequest();

        PathConfig config = (PathConfig)item.config();
        OrchestratorSettings settings = (OrchestratorSettings) item.partOfOrchestrator().settings();

        RequestParams params = (RequestParams) (item instanceof RequestAdapter
            ? ((RequestAdapter) item).adapt(input)
            : params().body(input));

        String path = config.pathValue;
        for (String name : params.pathParams.keySet()) {
            path = path.replace('{' + name + '}', EncodingUtil.urlEncode(String.valueOf(params.pathParams.get(name)), 'UTF-8'));
        }

        List<String> queryParts = new List<String>();
        for (String name : params.queryParams.keySet()) {
            queryParts.add(name + '=' + EncodingUtil.urlEncode(String.valueOf(params.queryParams.get(name)), 'UTF-8'));
        }
        if (!queryParts.isEmpty()) {
            path += '?' + String.join(queryParts, '&');
        }

        request.setEndpoint('callout:' + settings.name + path);
        request.setMethod(config.method);

        if (params.bodyValue != null) {
            request.setBody(params.bodyValue instanceof String ? (String) params.bodyValue : JSON.serialize(params.bodyValue));
        }

        for(String headerName : config.headers.keySet()) {
            request.setHeader(headerName, config.headers.get(headerName));
        }
        if(config.timeoutValue != null) {
            request.setTimeout(config.timeoutValue);
        }
        request.setCompressed(config.isCompressed);
        if (config.clientCertificateNameValue != null) {
            request.setClientCertificateName(config.clientCertificateNameValue);
        }

        if(config.responseTypeValue != null) {
            // handle response type if needed
        }

        OrgMockResponse activeOrgMock = activeOrgMock(item);
        HttpResponse response;
        if (activeOrgMock != null) {
            response = activeOrgMock.respond();
        } else {
            try {
                Http http = new Http();
                response = http.send(request);
            } catch (Exception e) {
                log(new CalloutResult(item, request, null, e));
                throw e;
            }
            if (response.getStatusCode() >= 400) {
                log(new CalloutResult(item, request, response, null));
            }
        }

        return JSON.deserialize(response.getBody(), config.responseTypeValue);
    }

    private static OrgMockResponse activeOrgMock(Item item) {
        if (!isScratchOrg || Test.isRunningTest() || !(item instanceof OrgMockable)) {
            return null;
        }
        for (OrgMock orgMock : ((OrgMockable) item).orgMocks()) {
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
        public HttpMock.HttpStubbing when(System.Type itemType) {
            Item item = (Item) itemType.newInstance();
            PathConfig config = (PathConfig) item.config();
            String path = config.pathValue.substringBefore('{'); // HttpMock matches by contains, so /posts/{postId} becomes /posts/

            HttpMock mock = new HttpMock();
            switch on config.method {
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

    private class PathConfig implements Config {
        private String descriptionValue;
        private Integer timeoutValue;
        private String pathValue;
        private String method;
        private Map<String, String> headers = new Map<String, String>();
        private Boolean isCompressed = false;
        private String clientCertificateNameValue;
        private System.Type responseTypeValue;
        private System.Type requestTypeValue;

        public Config description(String description) {
            this.descriptionValue = description;
            return this;
        }

        public Config timeout(Integer timeout) {
            this.timeoutValue = timeout;
            return this;
        }

        public Config getOn(String path) {
            this.pathValue = path;
            this.method = 'GET';
            return this;
        }

        public Config postOn(String path) {
            this.pathValue = path;
            this.method = 'POST';
            return this;
        }

        public Config putOn(String path) {
            this.pathValue = path;
            this.method = 'PUT';
            return this;
        }

        public Config patchOn(String path) {
            this.pathValue = path;
            this.method = 'PATCH';
            return this;
        }

        public Config deleteOn(String path) {
            this.pathValue = path;
            this.method = 'DELETE';
            return this;
        }
        
        public Config header(String name, String value) {
            this.headers.put(name, value);
            return this;
        }

        public Config compressed() {
            this.isCompressed = true;
            return this;
        }

        public Config clientCertificateName(String certificateName) {
            this.clientCertificateNameValue = certificateName;
            return this;
        }

        public Config responseType(System.Type type) {
            this.responseTypeValue = type;
            return this;
        }

        public Config requestType(System.Type type) {
            this.requestTypeValue = type;
            return this;
        }
    }

    private class RequestParams implements Params {
        private Map<String, Object> pathParams = new Map<String, Object>();
        private Map<String, Object> queryParams = new Map<String, Object>();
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

        public Params body(Object body) {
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

        public OrgMockResponse(String name) {
            this.name = name;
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

    private class OrchestratorSettings implements Settings {
        private String name;
        private String descriptionValue;
        private Integer timeoutValue;
        private Map<String, String> headers = new Map<String, String>();

        public OrchestratorSettings(String name) {
            this.name = name;
        }

        public Settings description(String text) {
            this.descriptionValue = text;
            return this;
        }

        public Settings timeout(Integer timeout) {
            this.timeoutValue = timeout;
            return this;
        }

        public Settings header(String name, String value) {
            this.headers.put(name, value);
            return this;
        }
    }

    private class CalloutResult implements Result {
        private Item itemValue;
        private HttpRequest requestValue;
        private HttpResponse responseValue;
        private Exception error;

        public CalloutResult(Item item, HttpRequest request, HttpResponse response, Exception error) {
            this.itemValue = item;
            this.requestValue = request;
            this.responseValue = response;
            this.error = error;
        }

        public Item item() {
            return this.itemValue;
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