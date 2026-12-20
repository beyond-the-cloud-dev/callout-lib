public with sharing class FakeApiGetPosts extends Callout.Endpoint implements Callout.Endpoint {
    public Callout.EndpointConfig config() {
        return Callout.GetOn('/posts')
            .description('Fake API Get Posts')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetPosts.Response.class);
    }

    public FakeApiGetPosts() {
        super('/posts');
    }

    public Callout.Api api() {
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
