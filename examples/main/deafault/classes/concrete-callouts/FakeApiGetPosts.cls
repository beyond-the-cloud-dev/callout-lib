public with sharing class FakeApiGetPosts implements Endpoint.Definition {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.GetOn('/posts')
            .description('Fake API Get Posts')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetPosts.Response.class);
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
