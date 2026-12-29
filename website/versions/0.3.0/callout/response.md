# Response

`Callout.send()` returns a `Callout.Response` for a status code below `400`. Any other status code throws a `Callout.ErrorResponseException`.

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
```

- `body()` is an `Object`. Cast it to the [response type](/0.3.0/configuration/response-types) of the endpoint.
- `body()` returns `null` when the body is empty, as with `204 No Content`, or when the endpoint has no response type.
- A body that is not valid JSON, such as an HTML page, throws a `JSONException` from `body()` and `bodyAsMap()`. `bodyAsBlob()` and `httpResponse()` still return it.
- Salesforce does not follow redirects. A `301` or `302` is returned like any other response.
- `HttpResponse.getHeader()` is case-sensitive, and many servers send header names in lower case. `getHeader('Location')` returns `null` when the server sent `location`.

## Callout.ErrorResponseException

**Signatures**

```apex
Integer statusCode();    // Status code
Object error();          // Body in its error response type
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

`error()` is an `Object`. Cast it to the [error response type](/0.3.0/configuration/response-types#errorresponsetype). It is `null` when no type is set, or when the body does not fit the type, such as HTML.

### Expected Status Codes

A facade method can turn a status code that you expect into a return value:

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

## No Response

When no response comes back, as with a read timeout, Salesforce throws a `CalloutException`. It reaches the caller unchanged:

```apex
try {
    FakeApiGetPost.Response post = FakeApiCallout.getPost(postId);
} catch (CalloutException e) {
    System.debug(e.getMessage()); // Read timed out
}
```
