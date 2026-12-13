public with sharing class FakeApiGetPost implements Callout.Item, Callout.RequestAdapter {
    public Callout.Config config() {
        return Callout.Config
            .description('Fake API Get Post')
            .timeout(20000)
            .getOn('/posts/{postId}')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiGetPost.Response.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object postId) {
        return Callout.params().path('postId', postId);
    }

    public class Response {
        public Integer id;
        public String title;
        public String body;
        public String author;
        public String category;
        public List<String> tags;
        public Integer likes;
        public Integer comments_count;
        public Datetime created_at;
    }
}
