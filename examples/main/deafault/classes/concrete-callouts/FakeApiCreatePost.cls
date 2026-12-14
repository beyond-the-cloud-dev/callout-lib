public with sharing class FakeApiCreatePost implements Callout.Item, Callout.RequestAdapter, Callout.OrgMockable {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Create Post')
            .timeout(20000)
            .postOn('/posts')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiCreatePost.Response.class)
            .requestType(FakeApiCreatePost.Request.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object request) {
        return Callout.params().body(request);
    }

    public List<Callout.OrgMock> orgMocks() {
        return new List<Callout.OrgMock>{
            Callout.orgMock('Created').statusCodeCreated().body(new Map<String, Object>{
                'success' => true,
                'message' => 'Mocked post created',
                'data' => new Map<String, Object>{ 'id' => 1001, 'title' => 'Mocked post' }
            }).asDefault(),
            Callout.orgMock('Server error').statusCodeInternalServerError().body('{"success":false,"message":"Server Error"}')
        };
    }

    public class Request {
        public String title;
        public String body;
        public String author;
        public List<String> tags;
    }

    public class Response {
        public Boolean success;
        public String message;
        public Post data;
    }

    public class Post {
        public Integer id;
        public String title;
        public String body;
        public String author;
        public List<String> tags;
        public Integer likes;
        public Integer comments_count;
        public Datetime created_at;
    }
}