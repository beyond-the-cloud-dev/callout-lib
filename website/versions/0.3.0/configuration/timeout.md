# Timeout

Set how long Salesforce waits for the response.

## timeout

**Signature**

```apex
Callout.ApiConfig timeout(Integer timeout); // All endpoints
Endpoint.Config timeout(Integer timeout);   // One endpoint
```

**Standard Apex**

```apex
HttpRequest request = new HttpRequest();
request.setTimeout(20000);
```

**Callout Lib**

```apex
// API
Callout.NamedCredential('FakeApi').timeout(20000);

// Endpoint
Endpoint.GetOn('/posts').timeout(60000);
```

- The timeout is in milliseconds, from 1 to 120,000.
- The endpoint wins over the API.
- Without a timeout, the Salesforce default of 10 seconds applies.

After the timeout, `Callout.send()` throws a `CalloutException`. See [No Response](/0.3.0/callout/response#no-response).
