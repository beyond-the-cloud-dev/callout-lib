# Headers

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

- For the same name, the request params win over the endpoint, and the endpoint wins over the API. Upper and lower case do not matter.
- A `null` value is skipped.

::: tip
No `Content-Type` is sent by default, even with a JSON body. Set it on the endpoints that send a body.
:::

For API keys and tokens, see [Secrets](/configuration/named-credential#secrets).
