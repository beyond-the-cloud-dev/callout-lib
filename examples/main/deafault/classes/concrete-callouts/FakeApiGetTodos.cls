public with sharing class FakeApiGetTodos implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Get Todos')
            .timeout(20000)
            .getOn('/todos')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiGetTodos.Response.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object input) {
        Request request = (Request) input;
        return Callout.params()
            .query('completed', request.completed)
            .query('limit', request.pageSize);
    }

    public class Request {
        public Boolean completed;
        public Integer pageSize;
    }

    public class Response {
        public List<Todo> data;
        public Meta meta;
    }

    public class Todo {
        public Integer id;
        public String title;
        public Boolean completed;
        public String priority;
    }

    public class Meta {
        public Integer total;
        public Integer count;
    }
}
