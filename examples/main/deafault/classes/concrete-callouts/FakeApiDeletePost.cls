public with sharing class FakeApiDeletePost implements Callout.Item, Callout.RequestAdapter {
    public Callout.Config config() {
        return Callout.Config
            .description('Fake API Delete Post')
            .timeout(20000)
            .deleteOn('/posts/{postId}')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiDeletePost.Response.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object postId) {
        return Callout.params().path('postId', postId);
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
