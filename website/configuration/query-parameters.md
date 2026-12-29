# Query Parameters

## query

**Signature**

```apex
Callout.ApiConfig query(String name, Object value); // All endpoints
Endpoint.Params query(String name, Object value);   // One call
```

**Standard Apex**

```apex
HttpRequest request = new HttpRequest();
request.setEndpoint('callout:FakeApi/posts?format=json&search=' + EncodingUtil.urlEncode(keyword, 'UTF-8'));
```

**Callout Lib**

```apex
// API
Callout.NamedCredential('FakeApi').query('format', 'json');

// Request params
Endpoint.Params().query('search', request.keyword);
```

- For the same name, the request params win over the API.
- A `null` value is skipped. In the request params, it keeps the parameter of the API.
- A parameter that is in both the API and the path of an endpoint is sent twice.

For encoding and lists, see [Request Params](/callout/params#query). For API keys and tokens, see [Secrets](/configuration/named-credential#secrets).
