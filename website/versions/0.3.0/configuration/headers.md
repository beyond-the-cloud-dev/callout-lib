# Headers

Set headers for a whole system, for one endpoint or for one call.

## header

**Signature**

```apex
Callout.ApiConfig header(String name, String value); // All endpoints
Endpoint.Config header(String name, String value);   // One endpoint
Endpoint.Params header(String name, String value);   // One call
```

**Standard Apex**

```apex
HttpRequest request = new HttpRequest();
request.setHeader('Accept', 'application/json');
request.setHeader('Content-Type', 'application/json');
request.setHeader('If-Match', etag);
```

**Callout Lib**

```apex
// API
Callout.NamedCredential('FakeApi').header('Accept', 'application/json');

// Endpoint
Endpoint.PutOn('/posts/{postId}').header('Content-Type', 'application/json');

// Request params
Endpoint.Params()
    .path('postId', request.postId)
    .header('If-Match', request.etag);
```

- For the same name, in any case, the request params win over the endpoint, and the endpoint wins over the API.
- A `null` value is skipped.

::: tip
Callout Lib adds no headers of its own, and Salesforce sends no `Content-Type`, even with a JSON body. Set `Accept: application/json` on the API, and `Content-Type: application/json` on the endpoints that send a body.
:::

For API keys and tokens, see [Secrets](/0.3.0/configuration/named-credential#secrets).
