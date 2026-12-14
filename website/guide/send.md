# Send & Response

`Callout.send()` builds the request of an endpoint, sends it and returns the deserialized response body.

```apex
public static Object send(Endpoint endpoint);
public static Object send(Endpoint endpoint, Object input);
```

| Parameter  | Description                                                                                                                                 |
| ---------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| `endpoint` | The [endpoint](/guide/endpoint) to send.                                                                                                    |
| `input`    | Passed to `params()` when the endpoint implements `Callout.Parameterized`; otherwise sent as the body. See [Request Params](/guide/params). |

Call it from a [facade method](/guide/api#facade-methods) and cast the result there:

```apex
public static FakeApiGetPost.Response getPost(Integer postId) {
    return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId);
}
```

## The Request

| Part               | Source                                                                                                                                                           |
| ------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Endpoint           | `callout:` + the Named Credential of the [facade](/guide/api) + the path with placeholders filled + the query string                                             |
| Method             | `getOn()`, `postOn()`, `putOn()`, `patchOn()` or `deleteOn()` of the [endpoint config](/guide/endpoint-config)                                                   |
| Body               | The body param: from `body()`, a `String` as it is and anything else as JSON; from `bodyAsBlob()`, binary; from `bodyDocument()`, XML. No body when none is set. |
| Headers            | The headers of the endpoint config, then the headers of the [request params](/guide/params#headers), which replace those with the same name                      |
| Timeout            | The timeout of the endpoint config, when set                                                                                                                     |
| Compression        | gzip, when the endpoint config is `compressed()`                                                                                                                 |
| Client certificate | The certificate named by `clientCertificateName()`, when set                                                                                                     |

The request goes out with `new Http().send(request)`. In a scratch org, when the endpoint has a default [org mock](/guide/org-mocks), the org mock answers instead and nothing is sent.

## The Response

The response body is deserialized with `JSON.deserialize(body, responseType)` into the type set by [`responseType()`](/guide/endpoint-config#response-type), and returned as `Object`.

`JSON.deserialize()` ignores JSON fields that the response type does not declare, and leaves fields that the JSON does not contain `null`.

::: warning Work in progress
Response handling is basic for now:

- **The status code is not checked.** A `404` or `500` body is deserialized into the response type like a `200` body, usually leaving every field `null`.
- **Only the body is returned.** The status code and the response headers are not available to the caller.
- **An empty body throws.** A response without a JSON body, such as `204 No Content`, cannot be deserialized.
- **Exceptions are not handled.** A `CalloutException` from `Http.send()`, such as a read timeout, reaches the caller unchanged. So does an exception from an org mock's `throwsException()`.

:::

Until status handling arrives, give the response type the fields of the error body too, when the system returns errors in JSON:

```apex
public class Response {
    public Boolean success;
    public String message; // set on success and on error
    public Post data;      // null on error
}
```

## Limits

- **One SOQL query per transaction.** The first `Callout.send()` of a transaction queries `Organization` to find out whether the org is a scratch org, and caches the answer. The query runs in every org and in Apex tests, also for endpoints without org mocks.
- **Salesforce callout limits apply.** At most 100 callouts per transaction and 120 seconds of total callout time, and no callout after uncommitted DML in the same transaction.
