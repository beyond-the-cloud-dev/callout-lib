public with sharing class FakeApiCreateUser implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Create User')
            .timeout(20000)
            .postOn('/users')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiCreateUser.Response.class)
            .requestType(FakeApiCreateUser.Request.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object request) {
        return Callout.params().body(request);
    }

    public class Request {
        public String name;
        public String username;
        public String email;
        public String role;
    }

    public class Response {
        public Boolean success;
        public String message;
        public User data;
    }

    public class User {
        public Integer id;
        public String name;
        public String username;
        public String email;
        public String role;
        public String avatar;
        public Datetime created_at;
    }
}
