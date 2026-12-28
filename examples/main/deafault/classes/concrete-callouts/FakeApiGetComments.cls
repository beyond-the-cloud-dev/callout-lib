public with sharing class FakeApiGetComments implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.GetOn('/comments')
            .description('Fake API Get Comments of a Post')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetComments.Response.class);
    }

    public Endpoint.Params params(Object postId) {
        return Endpoint.Params().query('post_id', postId);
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
