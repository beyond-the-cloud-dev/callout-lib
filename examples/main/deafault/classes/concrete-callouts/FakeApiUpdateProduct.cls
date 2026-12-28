public with sharing class FakeApiUpdateProduct implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.PutOn('/products/{productId}')
            .description('Fake API Update Product')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiUpdateProduct.Response.class)
            .requestType(FakeApiUpdateProduct.Request.class);
    }

    public Endpoint.Params params(Object input) {
        Request request = (Request) input;
        return Endpoint.Params().path('productId', request.productId).body(JSON.serialize(request, true));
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
