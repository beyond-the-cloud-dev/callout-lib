public with sharing class FakeApiUpdatePost implements Callout.Endpoint, Callout.Parameterized {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Update Post')
            .timeout(20000)
            .putOn('/posts/{postId}')
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiUpdatePost.Response.class)
            .requestType(FakeApiUpdatePost.Request.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.Params params(Object input) {
        Request request = (Request) input;
        return Callout.Params
            .path('postId', request.postId)
            .body(JSON.serialize(request, true)); // skip nulls, so only the fields that changed are sent
    }

    public class Request {
        public transient Integer postId; // goes to the path; transient keeps it out of the JSON body
        public String title;
        public String body;
    }

    public class Response {
        public Boolean success;
        public String message;
        public Post data;
    }

    public class Post {
        public Integer id;
        public String title;
        public String body;
        public String author;
        public Datetime updated_at;
    }
}
