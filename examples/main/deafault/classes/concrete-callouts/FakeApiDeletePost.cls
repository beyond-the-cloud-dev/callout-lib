public with sharing class FakeApiDeletePost implements Callout.Item, Callout.RequestAdapter, Callout.Mockable {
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

    public List<Callout.Mock> mocks() {
        return new List<Callout.Mock>{
            Callout.mock('Deleted').statusCodeOk().body('{"success":true,"message":"Mocked post deleted","id":1}').asDefault(),
            Callout.mock('Not found').statusCodeNotFound().body('{"success":false,"message":"Post not found."}')
        };
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
