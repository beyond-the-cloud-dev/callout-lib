public with sharing class FakeApiDeleteProduct implements Callout.Endpoint, Callout.Parameterized {
    public void config(Callout.EndpointConfig config) {
        config
            .description('Fake API Delete Product')
            .timeout(20000)
            .deleteOn('/products/{productId}')
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiDeleteProduct.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public void params(Callout.Params params, Object productId) {
        params.path('productId', productId);
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
