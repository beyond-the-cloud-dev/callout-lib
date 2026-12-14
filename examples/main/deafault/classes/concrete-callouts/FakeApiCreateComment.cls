public with sharing class FakeApiCreateComment implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Create Comment')
            .timeout(20000)
            .postOn('/comments')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiCreateComment.Response.class)
            .requestType(FakeApiCreateComment.Request.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object request) {
        return Callout.params().body(request);
    }

    public class Request {
        public Integer post_id;
        public String name;
        public String email;
        public String body;
    }

    public class Response {
        public Boolean success;
        public String message;
        public Comment data;
    }

    public class Comment {
        public Integer id;
        public Integer post_id;
        public String name;
        public String email;
        public String body;
        public Datetime created_at;
    }
}
