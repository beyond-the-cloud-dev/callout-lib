public with sharing class FakeApiCreateProduct implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Create Product')
            .timeout(20000)
            .postOn('/products')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiCreateProduct.Response.class)
            .requestType(FakeApiCreateProduct.Request.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object request) {
        return Callout.params().body(request);
    }

    public class Request {
        public String name;
        public Decimal price;
        public String category;
        public Integer stock;
    }

    public class Response {
        public Boolean success;
        public String message;
        public Product data;
    }

    public class Product {
        public Integer id;
        public String name;
        public Decimal price;
        public String category;
        public Integer stock;
        public Boolean in_stock;
        public Datetime created_at;
    }
}
