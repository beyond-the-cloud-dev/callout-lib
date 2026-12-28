public with sharing class FakeApiGetProduct implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.GetOn('/products/{productId}')
            .description('Fake API Get Product')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetProduct.Response.class);
    }

    public Endpoint.Params params(Object productId) {
        return Endpoint.Params().path('productId', productId);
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
