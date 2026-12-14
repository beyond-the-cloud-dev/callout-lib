public with sharing class FakeApiCreateTodo implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Create Todo')
            .timeout(20000)
            .postOn('/todos')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiCreateTodo.Response.class)
            .requestType(FakeApiCreateTodo.Request.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object request) {
        return Callout.params().body(request);
    }

    public class Request {
        public String title;
        public Boolean completed;
        public String priority;
    }

    public class Response {
        public Boolean success;
        public String message;
        public Todo data;
    }

    public class Todo {
        public Integer id;
        public String title;
        public Boolean completed;
        public String priority;
        public Datetime created_at;
    }
}
