public with sharing class FakeApiDeletePost implements Callout.Endpoint, Callout.Parameterized, Callout.OrgMockable {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Delete Post')
            .timeout(20000)
            .deleteOn('/posts/{postId}')
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiDeletePost.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.Params params(Object postId) {
        return Callout.Params.path('postId', postId);
    }

    public List<Callout.OrgMock> orgMocks() {
        return new List<Callout.OrgMock>{
            Callout.OrgMock.name('Deleted').statusCodeOk().body('{"success":true,"message":"Mocked post deleted","id":1}').asDefault(),
            Callout.OrgMock.name('Not found').statusCodeNotFound().body('{"success":false,"message":"Post not found."}')
        };
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
