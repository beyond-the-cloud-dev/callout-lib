public with sharing class FakeApiDeleteProduct implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Delete Product')
            .timeout(20000)
            .deleteOn('/products/{productId}')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiDeleteProduct.Response.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object productId) {
        return Callout.params().path('productId', productId);
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer id;
    }
}
