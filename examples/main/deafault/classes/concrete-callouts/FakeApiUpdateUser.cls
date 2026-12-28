public with sharing class FakeApiUpdateUser implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.PutOn('/users/{userId}')
            .description('Fake API Update User')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiUpdateUser.Response.class)
            .requestType(FakeApiUpdateUser.Request.class);
    }

    public Endpoint.Params params(Object input) {
        Request request = (Request) input;
        return Endpoint.Params().path('userId', request.userId).body(JSON.serialize(request, true));
    }

    public class Request {
        public transient Integer userId;
        public String name;
        public String email;
        public String role;
    }

    public class Response {
        public Boolean success;
        public String message;
        public User data;
    }

    public class User {
        public Integer id;
        public String name;
        public String email;
        public String role;
        public Datetime updated_at;
    }
}
