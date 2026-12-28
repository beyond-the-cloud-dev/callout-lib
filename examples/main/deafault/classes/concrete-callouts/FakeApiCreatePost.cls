public with sharing class FakeApiCreatePost implements Endpoint.Definition, Endpoint.OrgMockable {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.PostOn('/posts')
            .description('Fake API Create Post')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiCreatePost.Response.class)
            .requestType(FakeApiCreatePost.Request.class);
    }

    public List<Endpoint.OrgMock> orgMocks() {
        return new List<Endpoint.OrgMock>{
            Endpoint.OrgMock('Created')
                .statusCodeCreated()
                .body(new Map<String, Object>{ 'success' => true, 'message' => 'Mocked post created', 'data' => new Map<String, Object>{ 'id' => 1001, 'title' => 'Mocked post' } })
                .asDefault(),
            Endpoint.OrgMock('Server error').statusCodeInternalServerError().body('{"success":false,"message":"Server Error"}')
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
