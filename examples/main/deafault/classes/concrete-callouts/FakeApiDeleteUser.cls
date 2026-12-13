public with sharing class FakeApiDeleteUser implements Callout.Item, Callout.RequestAdapter {
    public Callout.Config config() {
        return Callout.Config
            .description('Fake API Delete User')
            .timeout(20000)
            .deleteOn('/users/{userId}')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiDeleteUser.Response.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object userId) {
        return Callout.params().path('userId', userId);
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
