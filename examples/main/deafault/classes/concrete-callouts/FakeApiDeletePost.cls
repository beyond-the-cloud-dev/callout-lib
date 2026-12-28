public with sharing class FakeApiDeletePost implements Endpoint.Definition, Endpoint.Parameterized, Endpoint.OrgMockable {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.DeleteOn('/posts/{postId}')
            .description('Fake API Delete Post')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiDeletePost.Response.class);
    }

    public Endpoint.Params params(Object postId) {
        return Endpoint.Params().path('postId', postId);
    }

    public List<Endpoint.OrgMock> orgMocks() {
        return new List<Endpoint.OrgMock>{
            Endpoint.OrgMock('Deleted').statusCodeOk().body('{"success":true,"message":"Mocked post deleted","id":1}').asDefault(),
            Endpoint.OrgMock('Not found').statusCodeNotFound().body('{"success":false,"message":"Post not found."}')
        };
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
