public with sharing class FakeApiGetPost implements Endpoint.Definition, Endpoint.Parameterized, Endpoint.OrgMockable {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.GetOn('/posts/{postId}')
            .description('Fake API Get Post')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetPost.Response.class);
    }

    public Endpoint.Params params(Object postId) {
        return Endpoint.Params().path('postId', postId);
    }

    public List<Endpoint.OrgMock> orgMocks() {
        return new List<Endpoint.OrgMock>{
            Endpoint.OrgMock('Found').statusCodeOk().body('{"id":1,"title":"Mocked post","author":"Callout Lib","created_at":"2026-12-13T10:00:00Z"}').asDefault(),
            Endpoint.OrgMock('Not found').statusCodeNotFound().body('{"error":"Not Found","message":"Post not found."}'),
            Endpoint.OrgMock('Server error').statusCodeInternalServerError().body('{"error":"Server Error"}'),
            Endpoint.OrgMock('Timeout').throwsException(new CalloutException('Read timed out'))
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
