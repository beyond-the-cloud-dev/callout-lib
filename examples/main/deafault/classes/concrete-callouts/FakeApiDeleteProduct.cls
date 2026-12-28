public with sharing class FakeApiDeleteProduct implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.DeleteOn('/products/{productId}')
            .description('Fake API Delete Product')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiDeleteProduct.Response.class);
    }

    public Endpoint.Params params(Object productId) {
        return Endpoint.Params().path('productId', productId);
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
