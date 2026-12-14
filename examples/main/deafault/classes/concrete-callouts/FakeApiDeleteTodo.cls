public with sharing class FakeApiDeleteTodo implements Callout.Endpoint, Callout.Parameterized {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Delete Todo')
            .timeout(20000)
            .deleteOn('/todos/{todoId}')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiDeleteTodo.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.Params params(Object todoId) {
        return Callout.params().path('todoId', todoId);
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
