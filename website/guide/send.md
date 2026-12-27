# Send & Response

`Callout.send()` builds the request of an endpoint, sends it and returns a `Callout.Response`:

```apex
Callout.send(endpoint);
Callout.send(endpoint, input);
```

The input goes to `params()` when the endpoint implements `Callout.Parameterized`. Otherwise it is the request body. See [Request Params](/guide/params).

Call `Callout.send()` from a [facade method](/guide/api#create-a-facade), and cast the body there:

```apex
public static FakeApiGetPost.Response getPost(Integer postId) {
    return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId).body();
}
```

## The Response

A status code below `400` returns a `Callout.Response`:

| Method           | Returns                                                                                                          |
| ---------------- | ---------------------------------------------------------------------------------------------------------------- |
| `body()`         | The body in the [response type](/guide/endpoint-config#response-types) of its status code. Cast it to that type. |
| `bodyAsMap()`    | The body as a `Map<String, Object>`, when it is a JSON object. It needs no response type.                        |
| `bodyAsBlob()`   | The raw body as a `Blob`, for a file such as a PDF.                                                              |
| `httpResponse()` | The `HttpResponse`, with the status code and the headers.                                                        |

```apex
Callout.Response response = Callout.send(new FakeApiCreatePost(), request);

Integer statusCode = response.httpResponse().getStatusCode();
FakeApiCreatePost.Response post = (FakeApiCreatePost.Response) response.body();
```

- `body()` returns `null` when the body is empty, as with `204 No Content`, or when no response type is set.
- A body that does not fit, such as an HTML page, throws a `JSONException` from `body()` and `bodyAsMap()`. `bodyAsBlob()` and `httpResponse()` still return it.
- Salesforce does not follow redirects. A `301` or `302` is returned like any other response.
- `HttpResponse.getHeader()` is case-sensitive, and many servers send header names in lower case. `getHeader('Location')` returns `null` when the server sent `location`.

## Error Responses

A status code of `400` or above throws `Callout.ErrorResponseException`:

```apex
try {
    FakeApiGetPost.Response post = FakeApiCallout.getPost(postId);
} catch (Callout.ErrorResponseException e) {
    FakeApiCallout.Error error = (FakeApiCallout.Error) e.error();
    System.debug(e.statusCode() + ': ' + error?.message);
}
```

| Method         | Returns                                                                                                                                       |
| -------------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `statusCode()` | The status code.                                                                                                                              |
| `error()`      | The body in the [error response type](/guide/api#error-response-type). `null` without a type, or when the body does not fit it, such as HTML. |
| `response()`   | The `HttpResponse`, with the raw body and the headers.                                                                                        |
| `getMessage()` | `Status code 404: ` and the body, cut to 1,000 characters.                                                                                    |

A facade method can turn an expected status code into a return value:

```apex
public static FakeApiGetPost.Response findPost(Integer postId) {
    try {
        return getPost(postId);
    } catch (Callout.ErrorResponseException e) {
        if (e.statusCode() == 404) {
            return null;
        }
        throw e;
    }
}
```

When no response comes back, as with a read timeout, the `CalloutException` from Salesforce reaches the caller unchanged.

## Mute Exceptions

With `muteExceptions()`, `Callout.send()` returns an empty response instead of throwing `Callout.ErrorResponseException` or a `CalloutException`. Every method of the empty response returns `null`:

```apex
public Callout.EndpointConfig config() {
    return Callout.PostOn('/events').muteExceptions();
}
```

Use it for a callout whose failure must not stop the caller, such as an analytics event. Set it in the endpoint config for one endpoint, or in the [API config](/guide/api#api-config) for the whole system.

- Muted errors are still [logged](/guide/logging).
- To detect a muted error, check `httpResponse()` for `null`. `body()` can be `null` after a success too.
- Setup errors are muted too, such as a Named Credential that does not exist.
- Other exceptions are still thrown, such as the one for a missing [path value](/guide/params#path).

## Limits

- A transaction can make 100 callouts and wait 120 seconds for them in total.
- Salesforce allows no callout after uncommitted DML in the same transaction.
- Callout Lib runs two SOQL queries when a transaction first uses it: one detects scratch orgs, the other finds your [logger](/guide/logging).
