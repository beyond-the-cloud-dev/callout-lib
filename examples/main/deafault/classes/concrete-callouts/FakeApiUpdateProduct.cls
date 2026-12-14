public with sharing class FakeApiUpdateProduct implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Update Product')
            .timeout(20000)
            .putOn('/products/{productId}')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiUpdateProduct.Response.class)
            .requestType(FakeApiUpdateProduct.Request.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object input) {
        Request request = (Request) input;
        return Callout.params()
            .path('productId', request.productId)
            .body(JSON.serialize(request, true));
    }

    public class Request {
        public transient Integer productId;
        public String name;
        public Decimal price;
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
        public Integer stock;
        public Datetime updated_at;
    }
}
