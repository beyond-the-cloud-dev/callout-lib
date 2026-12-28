public with sharing class FakeApiRegister implements Endpoint.Definition {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.PostOn('/auth/register')
            .description('Fake API Register')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiRegister.Response.class)
            .requestType(FakeApiRegister.Request.class);
    }

    public class Request {
        public String name;
        public String email;
        public String password;
    }

    public class Response {
        public Boolean success;
        public String message;
        public String token;
        public String token_type;
        public User user;
    }

    public class User {
        public Integer id;
        public String name;
        public String email;
        public String role;
        public Datetime created_at;
    }
}
