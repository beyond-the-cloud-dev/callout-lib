public with sharing class FakeApiGetProfile implements Callout.Endpoint {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Get Profile')
            .timeout(20000)
            .getOn('/auth/profile')
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetProfile.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public class Response {
        public Integer id;
        public String name;
        public String username;
        public String email;
        public String role;
        public String avatar;
        public String company;
        public Boolean token_authenticated;
        public Datetime joined_at;
    }
}
