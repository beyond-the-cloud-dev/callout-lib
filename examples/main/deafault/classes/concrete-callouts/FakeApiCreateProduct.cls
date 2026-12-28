public with sharing class FakeApiCreateProduct implements Endpoint.Definition {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.PostOn('/products')
            .description('Fake API Create Product')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiCreateProduct.Response.class)
            .requestType(FakeApiCreateProduct.Request.class);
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
