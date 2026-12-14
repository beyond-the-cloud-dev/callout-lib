public with sharing class FakeApiGetComments implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Get Comments of a Post')
            .timeout(20000)
            .getOn('/comments')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiGetComments.Response.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object postId) {
        return Callout.params().query('post_id', postId);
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
