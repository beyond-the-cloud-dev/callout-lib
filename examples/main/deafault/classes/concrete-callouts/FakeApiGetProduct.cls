public with sharing class FakeApiGetProduct implements Callout.Endpoint, Callout.Parameterized {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Get Product')
            .timeout(20000)
            .getOn('/products/{productId}')
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetProduct.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.Params params(Object productId) {
        return Callout.Params.path('productId', productId);
    }

    public class Response {
        public Integer id;
        public String name;
        public Decimal price;
        public String category;
        public String description;
        public Integer stock;
        public Decimal rating;
        public String image;
    }
}
