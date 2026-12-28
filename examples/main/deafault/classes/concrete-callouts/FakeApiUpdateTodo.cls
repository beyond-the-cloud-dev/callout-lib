public with sharing class FakeApiUpdateTodo implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.PutOn('/todos/{todoId}')
            .description('Fake API Update Todo')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiUpdateTodo.Response.class)
            .requestType(FakeApiUpdateTodo.Request.class);
    }

    public Endpoint.Params params(Object input) {
        Request request = (Request) input;
        return Endpoint.Params().path('todoId', request.todoId).body(JSON.serialize(request, true)); // skip nulls, so only the fields that changed are sent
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
