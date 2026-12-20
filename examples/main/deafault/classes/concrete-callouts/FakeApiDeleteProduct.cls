public with sharing class FakeApiDeleteProduct implements Callout.Endpoint, Callout.Parameterized {
    public Callout.EndpointConfig config() {
        return Callout.DeleteOn('/products/{productId}')
            .description('Fake API Delete Product')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiDeleteProduct.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.Params params(Object productId) {
        return Callout.Params().path('productId', productId);
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
