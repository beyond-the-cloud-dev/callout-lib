public with sharing class FakeApiDeleteUser implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.DeleteOn('/users/{userId}')
            .description('Fake API Delete User')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiDeleteUser.Response.class);
    }

    public Endpoint.Params params(Object userId) {
        return Endpoint.Params().path('userId', userId);
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
