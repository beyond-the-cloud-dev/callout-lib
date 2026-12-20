public with sharing class FakeApiGetUser implements Callout.Endpoint, Callout.Parameterized {
    public void config(Callout.EndpointConfig config) {
        config
            .description('Fake API Get User')
            .timeout(20000)
            .getOn('/users/{userId}')
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetUser.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public void params(Callout.Params params, Object userId) {
        params.path('userId', userId);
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
