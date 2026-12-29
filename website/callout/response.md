# Response

`Callout.send()` returns a `Callout.Response` for a status code from `200` to `299`. Any other status code throws a `Callout.ErrorResponseException`. To change this for a status code, see [Status Codes](/configuration/status-codes).

**Example**

```apex
Callout.Response response = Callout.send(new FakeApiCreatePost(), request);

FakeApiCreatePost.Response post = (FakeApiCreatePost.Response) response.body();
Integer statusCode = response.httpResponse().getStatusCode();
```

## Callout.Response

**Signatures**

```apex
Object body();                   // Body in its response type
Map<String, Object> bodyAsMap(); // JSON object, without a response type
Blob bodyAsBlob();               // Raw body, for a file such as a PDF
HttpResponse httpResponse();     // Status code and headers
Exception exception();           // Muted exception, null after a success
```

- `body()` is an `Object`. Cast it to the [response type](/configuration/response-types) of the endpoint.
- `body()` returns `null` when the body is empty, as with `204 No Content`, or when the status code has no response type.
- A body that is not valid JSON, such as an HTML page, throws a `JSONException` from `body()` and `bodyAsMap()`. `bodyAsBlob()` and `httpResponse()` still return it.
- [`exception()`](/advanced/mute-exceptions#exception) is for endpoints with `muteExceptions()`. Without it, `Callout.send()` throws the exception.
- `HttpResponse.getHeader()` is case-sensitive, and many servers send header names in lower case. `getHeader('Location')` returns `null` when the server sent `location`.

## Callout.ErrorResponseException

**Signatures**

```apex
Integer statusCode();    // Status code
Object error();          // Body in its response type
HttpResponse response(); // Raw body and headers
String getMessage();     // Status code, and up to 1,000 characters of the body
```

**Example**

```apex
try {
    FakeApiGetPost.Response post = FakeApiCallout.getPost(postId);
} catch (Callout.ErrorResponseException e) {
    FakeApiCallout.Error error = (FakeApiCallout.Error) e.error();
    System.debug(e.statusCode() + ': ' + error?.message);
}
```

`error()` is an `Object`. Cast it to the [error response type](/configuration/response-types#errorresponsetype). It is `null` when no type is set, or when the body does not fit the type, such as HTML.

Salesforce does not follow redirects, so a `301` or `302` is thrown too. The target is in the `Location` header of `response()`.

### Expected Status Codes

When a status code is a normal answer of the endpoint, make it a success with [`successCode()`](/configuration/status-codes#successcode). When only one facade method expects it, catch it there:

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

The [logger](/advanced/logger) still gets this response, because it runs before the exception is thrown.

## No Response

When no response comes back, as with a read timeout, Salesforce throws a `CalloutException`. It reaches the caller unchanged:

```apex
try {
    FakeApiGetPost.Response post = FakeApiCallout.getPost(postId);
} catch (CalloutException e) {
    System.debug(e.getMessage()); // Read timed out
}
```
