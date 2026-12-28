public with sharing class FakeApiGetUsers implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.GetOn('/users')
            .description('Fake API Get Users')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetUsers.Response.class);
    }

    public Endpoint.Params params(Object input) {
        Request request = (Request) input;
        return Endpoint.Params().query('role', request.role).query('search', request.keyword);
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
