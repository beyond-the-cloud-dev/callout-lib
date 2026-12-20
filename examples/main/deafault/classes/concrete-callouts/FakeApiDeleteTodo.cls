public with sharing class FakeApiDeleteTodo implements Callout.Endpoint, Callout.Parameterized {
    public void config(Callout.EndpointConfig config) {
        config
            .description('Fake API Delete Todo')
            .timeout(20000)
            .deleteOn('/todos/{todoId}')
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiDeleteTodo.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public void params(Callout.Params params, Object todoId) {
        params.path('todoId', todoId);
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
