public with sharing class FakeApiDeleteUser implements Callout.Endpoint, Callout.Parameterized {
    public Callout.EndpointConfig config() {
        return Callout.DeleteOn('/users/{userId}')
            .description('Fake API Delete User')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiDeleteUser.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.Params params(Object userId) {
        return Callout.Params().path('userId', userId);
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
