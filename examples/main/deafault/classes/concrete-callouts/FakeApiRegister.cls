public with sharing class FakeApiRegister implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Register')
            .timeout(20000)
            .postOn('/auth/register')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiRegister.Response.class)
            .requestType(FakeApiRegister.Request.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object request) {
        return Callout.params().body(request);
    }

    public class Request {
        public String name;
        public String email;
        public String password;
    }

    public class Response {
        public Boolean success;
        public String message;
        public String token;
        public String token_type;
        public User user;
    }

    public class User {
        public Integer id;
        public String name;
        public String email;
        public String role;
        public Datetime created_at;
    }
}
