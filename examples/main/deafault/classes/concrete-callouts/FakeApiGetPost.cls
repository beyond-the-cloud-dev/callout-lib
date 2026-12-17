public with sharing class FakeApiGetPost implements Callout.Endpoint, Callout.Parameterized, Callout.OrgMockable {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Get Post')
            .timeout(20000)
            .getOn('/posts/{postId}')
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetPost.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.Params params(Object postId) {
        return Callout.Params.path('postId', postId);
    }

    public List<Callout.OrgMock> orgMocks() {
        return new List<Callout.OrgMock>{
            Callout.OrgMock.name('Found').statusCodeOk().body('{"id":1,"title":"Mocked post","author":"Callout Lib","created_at":"2026-12-13T10:00:00Z"}').asDefault(),
            Callout.OrgMock.name('Not found').statusCodeNotFound().body('{"error":"Not Found","message":"Post not found."}'),
            Callout.OrgMock.name('Server error').statusCodeInternalServerError().body('{"error":"Server Error"}'),
            Callout.OrgMock.name('Timeout').throwsException(new CalloutException('Read timed out'))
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
