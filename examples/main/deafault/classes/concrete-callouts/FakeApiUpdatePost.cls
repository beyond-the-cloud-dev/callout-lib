public with sharing class FakeApiUpdatePost implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.PutOn('/posts/{postId}')
            .description('Fake API Update Post')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiUpdatePost.Response.class)
            .requestType(FakeApiUpdatePost.Request.class);
    }

    public Endpoint.Params params(Object input) {
        Request request = (Request) input;
        return Endpoint.Params().path('postId', request.postId).body(JSON.serialize(request, true)); // skip nulls, so only the fields that changed are sent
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
