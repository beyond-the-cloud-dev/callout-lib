public with sharing class FakeApiGetProfile implements Endpoint.Definition {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.GetOn('/auth/profile')
            .description('Fake API Get Profile')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetProfile.Response.class);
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
