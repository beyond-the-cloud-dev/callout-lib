public with sharing class FakeApiGetUsers implements Callout.Endpoint, Callout.Parameterized {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Get Users')
            .timeout(20000)
            .getOn('/users')
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetUsers.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.Params params(Object input) {
        Request request = (Request) input;
        return Callout.Params
            .query('role', request.role)
            .query('search', request.keyword);
    }

    public class Request {
        public String role;
        public String keyword;
    }

    public class Response {
        public List<User> data;
        public Meta meta;
    }

    public class User {
        public Integer id;
        public String name;
        public String username;
        public String email;
        public String role;
        public String company;
    }

    public class Meta {
        public Integer total;
        public Integer count;
    }
}
