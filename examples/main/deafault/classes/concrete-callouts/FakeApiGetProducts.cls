public with sharing class FakeApiGetProducts implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .description('Fake API Get Products')
            .timeout(20000)
            .getOn('/products')
            .header('Content-Type', 'application/json')
            .responseType(FakeApiGetProducts.Response.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object input) {
        Request request = (Request) input;
        return Callout.params()
            .query('category', request.category)
            .query('search', request.keyword)
            .query('limit', request.pageSize);
    }

    public class Request {
        public String category;
        public String keyword;
        public Integer pageSize;
    }

    public class Response {
        public List<Product> data;
        public Meta meta;
    }

    public class Product {
        public Integer id;
        public String name;
        public Decimal price;
        public String category;
        public String description;
        public Integer stock;
        public Decimal rating;
        public String image;
    }

    public class Meta {
        public Integer total;
        public Integer count;
        public List<String> categories;
    }
}
