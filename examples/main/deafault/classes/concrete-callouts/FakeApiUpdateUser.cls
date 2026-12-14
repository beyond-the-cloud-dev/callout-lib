public with sharing class FakeApiUpdateUser implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Update User')
            .timeout(20000)
            .putOn('/users/{userId}')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiUpdateUser.Response.class)
            .requestType(FakeApiUpdateUser.Request.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object input) {
        Request request = (Request) input;
        return Callout.params()
            .path('userId', request.userId)
            .body(JSON.serialize(request, true));
    }

    public class Request {
        public transient Integer userId;
        public String name;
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
        public String email;
        public String role;
        public Datetime updated_at;
    }
}
