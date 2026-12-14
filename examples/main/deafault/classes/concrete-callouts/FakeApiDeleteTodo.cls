public with sharing class FakeApiDeleteTodo implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Delete Todo')
            .timeout(20000)
            .deleteOn('/todos/{todoId}')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiDeleteTodo.Response.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object todoId) {
        return Callout.params().path('todoId', todoId);
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
