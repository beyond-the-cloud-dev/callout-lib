public with sharing class FakeApiGetComments implements Callout.Endpoint, Callout.Parameterized {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Get Comments of a Post')
            .timeout(20000)
            .getOn('/comments')
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetComments.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.Params params(Object postId) {
        return Callout.Params.query('post_id', postId);
    }

    public class Response {
        public List<Comment> data;
        public Integer count;
    }

    public class Comment {
        public Integer id;
        public Integer post_id;
        public String name;
        public String email;
        public String body;
    }
}
