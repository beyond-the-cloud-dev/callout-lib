public abstract without sharing class Callout {
    public interface Item {
        Config config(); // maybe optional? maybe another interface?
        Orchestrator partOfOrchestrator(); // required
    }

    public interface Orchestrator {
        Settings settings(); // required
    }

    public interface Config { // TODO rename it
        Config description(String description);
        Config timeout(Integer timeout);
        Config getOn(String path);
        Config header(String name, String value);
        Config responseType(System.Type type);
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

    public static Object send(Item item) { //TODO Add posibility to pass inputs // it shoudn't be public
        HttpRequest request = new HttpRequest();

        PathConfig config = (PathConfig)item.config();
        OrchestratorSettings settings = (OrchestratorSettings) item.partOfOrchestrator().settings();

        request.setEndpoint('callout:' + settings.name + config.pathValue);
        request.setMethod(config.method);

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
        
        public Config header(String name, String value) {
            this.headers.put(name, value);
            return this;
        }

        public Config responseType(System.Type type) {
            this.responseTypeValue = type;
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