public with sharing class FakeApiGetPosts implements Callout.Item {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Get Posts')
            .timeout(20000)
            .getOn('/posts')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiGetPosts.Response.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public class Response {
        public List<Post> data;
    }

    public class Post {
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