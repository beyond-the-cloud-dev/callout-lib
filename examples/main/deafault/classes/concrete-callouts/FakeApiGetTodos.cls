public with sharing class FakeApiGetTodos implements Callout.Endpoint, Callout.Parameterized {
    public void config(Callout.EndpointConfig config) {
        config.description('Fake API Get Todos').timeout(20000).getOn('/todos').header('Content-Type', 'application/json').successResponseType(FakeApiGetTodos.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public void params(Callout.Params params, Object input) {
        Request request = (Request) input;
        params.query('completed', request.completed).query('limit', request.pageSize);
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
