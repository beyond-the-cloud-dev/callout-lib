public with sharing class FakeApiGetProduct implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Get Product')
            .timeout(20000)
            .getOn('/products/{productId}')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiGetProduct.Response.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object productId) {
        return Callout.params().path('productId', productId);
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
