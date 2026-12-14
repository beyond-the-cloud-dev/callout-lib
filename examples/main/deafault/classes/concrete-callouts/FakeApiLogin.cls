public with sharing class FakeApiLogin implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Login')
            .timeout(20000)
            .postOn('/auth/login')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiLogin.Response.class)
            .requestType(FakeApiLogin.Request.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object request) {
        return Callout.params().body(request);
    }

    public class Request {
        public String email;
        public String password;
    }

    public class Response {
        public Boolean success;
        public String message;
        public String token;
        public String token_type;
        public Integer expires_in;
        public User user;
    }

    public class User {
        public Integer id;
        public String name;
        public String email;
        public String role;
    }
}
