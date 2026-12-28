public with sharing class FakeApiGetProducts implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.GetOn('/products')
            .description('Fake API Get Products')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetProducts.Response.class);
    }

    public Endpoint.Params params(Object input) {
        Request request = (Request) input;
        return Endpoint.Params().query('category', request.category).query('search', request.keyword).query('limit', request.pageSize);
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
