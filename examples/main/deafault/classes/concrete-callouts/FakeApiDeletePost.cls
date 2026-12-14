public with sharing class FakeApiDeletePost implements Callout.Item, Callout.RequestAdapter, Callout.OrgMockable {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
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

    public List<Callout.OrgMock> orgMocks() {
        return new List<Callout.OrgMock>{
            Callout.orgMock('Deleted').statusCodeOk().body('{"success":true,"message":"Mocked post deleted","id":1}').asDefault(),
            Callout.orgMock('Not found').statusCodeNotFound().body('{"success":false,"message":"Post not found."}')
        };
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
