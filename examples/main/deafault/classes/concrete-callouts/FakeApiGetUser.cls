public with sharing class FakeApiGetUser implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.GetOn('/users/{userId}')
            .description('Fake API Get User')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetUser.Response.class);
    }

    public Endpoint.Params params(Object userId) {
        return Endpoint.Params().path('userId', userId);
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
