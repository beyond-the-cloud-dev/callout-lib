public with sharing class FakeApiGetTodos implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.GetOn('/todos')
            .description('Fake API Get Todos')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetTodos.Response.class);
    }

    public Endpoint.Params params(Object input) {
        Request request = (Request) input;
        return Endpoint.Params().query('completed', request.completed).query('limit', request.pageSize);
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
