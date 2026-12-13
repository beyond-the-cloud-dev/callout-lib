public with sharing class FakeApiGetPost implements Callout.Item, Callout.RequestAdapter, Callout.Mockable {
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

    public List<Callout.Mock> mocks() {
        return new List<Callout.Mock>{
            Callout.mock('Found').statusCodeOk().body('{"id":1,"title":"Mocked post","author":"Callout Lib","created_at":"2026-12-13T10:00:00Z"}').asDefault(),
            Callout.mock('Not found').statusCodeNotFound().body('{"error":"Not Found","message":"Post not found."}'),
            Callout.mock('Server error').statusCodeInternalServerError().body('{"error":"Server Error"}'),
            Callout.mock('Timeout').throwsException(new CalloutException('Read timed out'))
        };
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
