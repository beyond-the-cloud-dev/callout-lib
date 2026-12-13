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

    public interface Config { // TODO rename it        
        Config getOn(String path);
        Config postOn(String path);
        Config putOn(String path);
        Config deleteOn(String path);

        Config description(String description);
        Config timeout(Integer timeout);
        Config header(String name, String value);
        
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

        if(config.responseTypeValue != null) {
            // handle response type if needed
        }

        Http http = new Http();
        HttpResponse response = http.send(request);

        return JSON.deserialize(response.getBody(), config.responseTypeValue);
    }

    // implementation

    private class PathConfig implements Config {
        private String descriptionValue;
        private Integer timeoutValue;
        private String pathValue;
        private String method;
        private Map<String, String> headers = new Map<String, String>();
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

        public Config deleteOn(String path) {
            this.pathValue = path;
            this.method = 'DELETE';
            return this;
        }
        
        public Config header(String name, String value) {
            this.headers.put(name, value);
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
}