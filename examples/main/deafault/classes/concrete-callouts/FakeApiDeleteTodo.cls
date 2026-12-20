public with sharing class FakeApiDeleteTodo implements Callout.Endpoint, Callout.Parameterized {
    public Callout.EndpointConfig config() {
        return Callout.DeleteOn('/todos/{todoId}')
            .description('Fake API Delete Todo')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiDeleteTodo.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.Params params(Object todoId) {
        return Callout.Params().path('todoId', todoId);
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
