public with sharing class FakeApiGetComments implements Callout.Endpoint, Callout.Parameterized {
    public void config(Callout.EndpointConfig config) {
        config
            .description('Fake API Get Comments of a Post')
            .timeout(20000)
            .getOn('/comments')
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetComments.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public void params(Callout.Params params, Object postId) {
        params.query('post_id', postId);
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
