public with sharing class FakeApiGetUser implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Get User')
            .timeout(20000)
            .getOn('/users/{userId}')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiGetUser.Response.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object userId) {
        return Callout.params().path('userId', userId);
    }

    public class Response {
        public Integer id;
        public String name;
        public String username;
        public String email;
        public String role;
        public String phone;
        public String website;
        public String company;
    }
}
