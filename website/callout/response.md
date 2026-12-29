# Response

| Result                                     | `Callout.send()`                                                             |
| ------------------------------------------ | ---------------------------------------------------------------------------- |
| Status code from `200` to `299`            | Returns a [`Callout.Response`](#callout-response)                            |
| Any other status code, including redirects | Throws a [`Callout.ErrorResponseException`](#callout-errorresponseexception) |
| No response, such as a read timeout        | Throws a [`CalloutException`](#no-response)                                  |

To change what counts as an error, see [Status Codes](/configuration/status-codes).

**Example**

```apex
Callout.Response response = Callout.send(new FakeApiCreatePost(), request);

FakeApiCreatePost.Response post = (FakeApiCreatePost.Response) response.body();
Integer statusCode = response.httpResponse().getStatusCode();
```

## Callout.Response

**Signature**

```apex
public interface Response {
    Object body();                   // Body in its response type
    Map<String, Object> bodyAsMap(); // JSON object, without a response type
    Blob bodyAsBlob();               // Raw body, for a file such as a PDF
    HttpResponse httpResponse();     // Status code and headers
    Exception exception();           // Only with muteExceptions(), null after a success
}
```

- Cast `body()` to the [response type](/configuration/response-types). It is `null` when the body is empty or has no response type.
- `body()` and `bodyAsMap()` throw a `JSONException` when the body is not valid JSON, such as an HTML page.
- `HttpResponse.getHeader()` is case-sensitive: `getHeader('Location')` returns `null` when the server sent `location`.

## Callout.ErrorResponseException

**Signature**

```apex
public class ErrorResponseException extends Exception {
    Integer statusCode();    // Status code
    Object error();          // Body in its response type
    HttpResponse response(); // Raw body and headers
    String getMessage();     // Status code, and up to 1,000 characters of the body
}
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

Cast `error()` to the [error response type](/configuration/response-types#errorresponsetype). It is `null` when no type is set, or when the body does not fit the type.

## No Response

```apex
try {
    FakeApiGetPost.Response post = FakeApiCallout.getPost(postId);
} catch (CalloutException e) {
    System.debug(e.getMessage()); // Read timed out
}
```
