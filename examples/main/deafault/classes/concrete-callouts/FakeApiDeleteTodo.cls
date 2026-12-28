public with sharing class FakeApiDeleteTodo implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.DeleteOn('/todos/{todoId}')
            .description('Fake API Delete Todo')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiDeleteTodo.Response.class);
    }

    public Endpoint.Params params(Object todoId) {
        return Endpoint.Params().path('todoId', todoId);
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
