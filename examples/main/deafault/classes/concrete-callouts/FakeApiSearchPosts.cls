public with sharing class FakeApiSearchPosts implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.GetOn('/posts')
            .description('Fake API Search Posts')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiSearchPosts.Response.class);
    }

    public Endpoint.Params params(Object input) {
        Request request = (Request) input;
        return Endpoint.Params()
            .query('search', request.keyword) // search and limit are reserved words in Apex
            .query('author', request.author)
            .query('page', request.page)
            .query('limit', request.pageSize);
    }

    public class Request {
        public String keyword;
        public String author;
        public Integer page;
        public Integer pageSize;
    }

    public class Response {
        public List<Post> data;
        public Meta meta;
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

    public class Meta {
        public Integer total;
        public Integer page;
        public Integer total_pages;
    }
}
