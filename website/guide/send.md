# Send & Response

`Callout.send()` builds the request of an endpoint, sends it and returns a `Callout.Response`. A response with a status code of `400` or above throws `Callout.ErrorResponseException` instead.

```apex
public static Callout.Response send(Endpoint endpoint);
public static Callout.Response send(Endpoint endpoint, Object input);
```

| Parameter  | Description                                                                                                                                 |
| ---------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| `endpoint` | The [endpoint](/guide/endpoint) to send.                                                                                                    |
| `input`    | Passed to `params()` when the endpoint implements `Callout.Parameterized`; otherwise sent as the body. See [Request Params](/guide/params). |

Call it from a [facade method](/guide/api#facade-methods), and read and cast the body there:

```apex
public static FakeApiGetPost.Response getPost(Integer postId) {
    return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId).body();
}
```

## The Request

| Part               | Source                                                                                                                                                                                                                                 |
| ------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Endpoint           | `callout:` + the Named Credential of the [facade](/guide/api) + the path with placeholders filled + the query string                                                                                                                   |
| Method             | `getOn()`, `postOn()`, `putOn()`, `patchOn()` or `deleteOn()` of the [endpoint config](/guide/endpoint-config)                                                                                                                         |
| Body               | The body param: from `body()`, a `String` as it is and anything else as JSON; from `bodyAsForm()`, form-urlencoded fields; from `bodyAsBlob()`, binary; from `bodyDocument()`, XML. No body when none is set.                          |
| Headers            | The headers of the [API config](/guide/api#timeout-and-headers), then those of the endpoint config, then those of the [request params](/guide/params#headers). A later header replaces an earlier one with the same name, in any case. |
| Timeout            | The timeout of the endpoint config, or else of the API config, when set                                                                                                                                                                |
| Compression        | gzip, when the endpoint config is `compressed()`                                                                                                                                                                                       |
| Client certificate | The certificate named by `clientCertificateName()`, when set                                                                                                                                                                           |

The request goes out with `new Http().send(request)`. In a scratch org, when the endpoint has a default [org mock](/guide/org-mocks), the org mock answers instead and nothing is sent.

After the callout, Callout Lib passes the result to the [logger](/guide/logging) when the logging setting asks for it. By default, it does so for a status code of `400` and above and for an exception from `Http.send()`.

## The Response

The status code decides what `Callout.send()` does with the response:

| Status code     | Result                                                                                                                                                                                                                                |
| --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Below `400`     | A `Callout.Response` is returned.                                                                                                                                                                                                     |
| `400` and above | `Callout.ErrorResponseException` is thrown, with the body deserialized into the response type. See [Error Responses](#error-responses). With [`muteExceptions()`](#mute-exceptions), an empty `Callout.Response` is returned instead. |

`Callout.Response` gives the body in the form the caller asks for:

| Method           | Returns                                                                                                                                                                                 |
| ---------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `body()`         | `Object`: the body deserialized into the response type of the status code. Cast it to that type.                                                                                        |
| `bodyAsMap()`    | `Map<String, Object>`: the body deserialized with `JSON.deserializeUntyped()`. It needs no response type. A body that is a JSON array, such as `[{"id": 1}]`, throws a `TypeException`. |
| `bodyAsBlob()`   | `Blob`: the raw body, for a file such as a PDF.                                                                                                                                         |
| `httpResponse()` | `HttpResponse`: the status code, the headers and the raw body.                                                                                                                          |

```apex
Callout.Response response = Callout.send(new FakeApiCreatePost(), request);

Integer statusCode = response.httpResponse().getStatusCode();
FakeApiCreatePost.Response post = (FakeApiCreatePost.Response) response.body();
```

The body is read when a method is called, not in `Callout.send()`. A body that does not fit the response type, such as an HTML page, throws a `JSONException` from `body()` and `bodyAsMap()`, while `bodyAsBlob()` and `httpResponse()` still return it.

::: warning Response header names
`HttpResponse.getHeader()` is case-sensitive, and many servers send header names in lower case, as HTTP/2 does: `getHeader('Location')` returns `null` when the server sent `location`. When the case is not known, find the name in `getHeaderKeys()` with `equalsIgnoreCase()`. An [org mock](/guide/org-mocks) keeps the case it is given, so check the lookup against the real system too.
:::

The response type of a status code is the first one set of:

1. [`responseTypeForCode()`](/guide/endpoint-config#response-types) of the endpoint config, for that status code.
2. Below `400`: [`successResponseType()`](/guide/endpoint-config#response-types) of the endpoint config.
3. `400` and above: [`errorResponseType()`](/guide/endpoint-config#response-types) of the endpoint config, then [`errorResponseType()`](/guide/api#error-response-type) of the API config.

`body()` deserializes with `JSON.deserialize(body, type)`. It ignores JSON fields that the type does not declare, and leaves fields that the JSON does not contain `null`. An empty body, such as the one of `204 No Content`, and a status code without a response type give `null`. `bodyAsMap()` returns `null` for an empty body too.

## Error Responses

Catch `Callout.ErrorResponseException` to handle a status code of `400` or above:

```apex
try {
    FakeApiGetPost.Response post = FakeApiCallout.getPost(postId);
} catch (Callout.ErrorResponseException e) {
    FakeApiCallout.Error error = (FakeApiCallout.Error) e.error();
    System.debug(e.statusCode() + ': ' + error.message);
}
```

| Method         | Returns                                                                                                                                                                                        |
| -------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `statusCode()` | The status code of the response.                                                                                                                                                               |
| `error()`      | The body deserialized into the response type of the status code. `null` when the body is empty, no type is set, or the body cannot be deserialized, such as an HTML error page from a gateway. |
| `response()`   | The `HttpResponse`, with the raw body and the headers.                                                                                                                                         |
| `getMessage()` | `Status code 404: ` followed by the body, or only `Status code 404` when the body is empty.                                                                                                    |

A facade method can turn an expected status code into a return value:

```apex
public static FakeApiGetPost.Response findPost(Integer postId) {
    try {
        return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId).body();
    } catch (Callout.ErrorResponseException e) {
        if (e.statusCode() == 404) {
            return null;
        }
        throw e;
    }
}
```

An [org mock](/guide/org-mocks) with an error status code throws the exception too, so a scratch org shows how the app handles the error.

::: warning Work in progress
Exceptions are not handled yet. A `CalloutException` from `Http.send()`, such as a read timeout, reaches the caller unchanged. So does an exception from an org mock's `throwsException()`. The only alternative is [`muteExceptions()`](#mute-exceptions), which turns a `CalloutException` into an empty response.
:::

## Mute Exceptions

`muteExceptions()` makes `Callout.send()` return an empty response instead of throwing: `body()`, `bodyAsMap()`, `bodyAsBlob()` and `httpResponse()` all return `null`. Call it in the [endpoint config](/guide/endpoint-config#mute-exceptions) for one endpoint, or in the [API config](/guide/api#mute-exceptions) for every endpoint of the system:

```apex
public Callout.EndpointConfig config() {
    return Callout.EndpointConfig.postOn('/events').muteExceptions();
}
```

| Without `muteExceptions()`                                                                                      | With `muteExceptions()`       |
| --------------------------------------------------------------------------------------------------------------- | ----------------------------- |
| `Callout.ErrorResponseException`, for a status code of `400` and above                                          | An empty response is returned |
| `CalloutException` from `Http.send()`, such as a read timeout, or from an org mock's `throwsException()`        | An empty response is returned |
| Any other exception, such as a `JSONException` from `body()` when a success body does not fit its response type | Still thrown                  |

Use it for a callout whose failure must not stop the caller, such as sending an analytics event.

- **The error is still logged.** Muting does not change the [logging](/guide/logging#muted-exceptions). With the default `logErrors()`, the logger receives every muted error.
- **`body()` alone cannot tell a muted error from a success.** An empty body and a status code without a response type give `null` too. `httpResponse()` can: it returns `null` only for a muted error.
- **The endpoint cannot opt out.** When the API config mutes exceptions, every endpoint of the system is muted.
- **Setup errors are muted too.** A Named Credential that does not exist, or that the user has no access to, fails with a `CalloutException`, so a muted endpoint returns an empty response. Only the logger sees the error.

To turn only some status codes into `null`, catch `Callout.ErrorResponseException` instead, as in `findPost()` above.

## Limits

- **Up to two SOQL queries per transaction.** The first `Callout.send()` of a transaction queries `Organization` to find out whether the org is a scratch org, and caches the answer. The query runs in every org and in Apex tests, also for endpoints without org mocks. The first logged callout of a transaction queries `ApexTypeImplementor` to [find the logger](/guide/logging#create-a-logger).
- **Salesforce callout limits apply.** At most 100 callouts per transaction and 120 seconds of total callout time, and no callout after uncommitted DML in the same transaction.
