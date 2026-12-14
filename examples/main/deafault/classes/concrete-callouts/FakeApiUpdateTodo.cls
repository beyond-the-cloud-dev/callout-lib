public with sharing class FakeApiUpdateTodo implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Update Todo')
            .timeout(20000)
            .putOn('/todos/{todoId}')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiUpdateTodo.Response.class)
            .requestType(FakeApiUpdateTodo.Request.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object input) {
        Request request = (Request) input;
        return Callout.params()
            .path('todoId', request.todoId)
            .body(JSON.serialize(request, true)); // skip nulls, so only the fields that changed are sent
    }

    public class Request {
        public transient Integer todoId;
        public String title;
        public Boolean completed;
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
        public Datetime updated_at;
    }
}
