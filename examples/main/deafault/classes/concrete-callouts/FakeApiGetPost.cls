public with sharing class FakeApiGetPost implements Callout.Item, Callout.RequestAdapter, Callout.OrgMockable {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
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

    public List<Callout.OrgMock> orgMocks() {
        return new List<Callout.OrgMock>{
            Callout.orgMock('Found').statusCodeOk().body('{"id":1,"title":"Mocked post","author":"Callout Lib","created_at":"2026-12-13T10:00:00Z"}').asDefault(),
            Callout.orgMock('Not found').statusCodeNotFound().body('{"error":"Not Found","message":"Post not found."}'),
            Callout.orgMock('Server error').statusCodeInternalServerError().body('{"error":"Server Error"}'),
            Callout.orgMock('Timeout').throwsException(new CalloutException('Read timed out'))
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
