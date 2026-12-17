# Request Params

Request params carry the caller's input into the request: values for path placeholders, query parameters, headers and the body.

## Input as the Body

When the endpoint does not implement `Callout.Parameterized`, the input of `Callout.send()` becomes the request body:

```apex
public static FakeApiCreatePost.Response createPost(FakeApiCreatePost.Request request) {
    return (FakeApiCreatePost.Response) Callout.send(new FakeApiCreatePost(), request).body();
}
```

`Callout.send(endpoint)` without input sends no body.

## Parameterized Endpoints

An endpoint that implements `Callout.Parameterized` builds the params itself. Its `params(Object input)` method receives the input of `Callout.send()` and returns the params built with `Callout.Params`:

```apex
public interface Parameterized {
    Params params(Object input);
}
```

```apex
public with sharing class FakeApiGetPost implements Callout.Endpoint, Callout.Parameterized {
    // config() and api()

    public Callout.Params params(Object postId) {
        return Callout.Params.path('postId', postId);
    }
}
```

The input is an `Object`. Cast it to the type the facade method passes in, such as the endpoint's `Request` class. When `params()` returns `null`, the request is sent without params.

## Path

`path(String name, Object value)` fills the `{name}` placeholder of the [endpoint config](/guide/endpoint-config#method-and-path) path:

```apex
// Endpoint config: deleteOn('/posts/{postId}')
public Callout.Params params(Object postId) {
    return Callout.Params.path('postId', postId);
}
```

`FakeApiCallout.deletePost(42)` sends `DELETE callout:FakeApi/posts/42`.

- The value is converted to text, see [Values](#values), and URL-encoded with `EncodingUtil.urlEncode(value, 'UTF-8')`, with a space as `%20`: `John Smith` becomes `John%20Smith`.
- A placeholder without a value, or with a `null` value, throws an `IllegalArgumentException` before anything is sent: `Missing value for the path placeholder {postId} in /posts/{postId}.`
- A blank value, `.` or `..` throws an `IllegalArgumentException` too, because it would send the request somewhere else: `/users/../orders` reaches the server as `/orders`, and `/posts/` with an empty Id as the list of posts.
- A path param without a placeholder is ignored.

## Query

`query(String name, Object value)` adds a query parameter:

```apex
public Callout.Params params(Object input) {
    Request request = (Request) input;
    return Callout.Params
        .query('search', request.keyword) // search and limit are reserved words in Apex
        .query('author', request.author)
        .query('page', request.page)
        .query('limit', request.pageSize);
}
```

```apex
FakeApiSearchPosts.Request request = new FakeApiSearchPosts.Request();
request.keyword = 'apex';
request.page = 1;

FakeApiSearchPosts.Response response = FakeApiCallout.searchPosts(request);
// GET callout:FakeApi/posts?search=apex&page=1
```

- A `null` value is skipped, so optional filters need no `if`.
- Names and values are URL-encoded with `EncodingUtil.urlEncode(value, 'UTF-8')`: `filter[name]` is sent as `filter%5Bname%5D`, which servers read as `filter[name]`. Values are converted to text first, see [Values](#values).
- A name is sent once. A second `query()` with the same name replaces the value, so `tag=a&tag=b` cannot be built.
- The parameters are joined with `&` and appended to the path after `?`, or after `&` when the path has a query string of its own.

::: info Spaces
In a query string, a space is encoded as `+`, which servers read as a space. In a path, most servers read `+` as a plus sign, so a space in a path value is encoded as `%20` instead.
:::

## Values

Path params, query parameters and [form fields](#form) take any value and convert it to text before it is URL-encoded:

| Value         | Sent as                                                                     |
| ------------- | --------------------------------------------------------------------------- |
| `Date`        | `2026-12-17`                                                                |
| `Datetime`    | `2026-12-17T10:05:07.000Z`, in GMT: the format `JSON.serialize()` uses too  |
| A number      | Plain digits, never scientific notation: `12345678.9`, `0.0000001`, `12.50` |
| Anything else | `String.valueOf()`: `true` for a `Boolean`                                  |

A list becomes `(1, 2)`, which no API expects. Join it yourself, in the format the API reads:

```apex
Callout.Params.query('ids', String.join(request.ids, ','));
```

## Headers

`header(String name, String value)` sets a request header for this call. Use it for values that change from call to call, such as an ETag, an idempotency key or a correlation Id:

```apex
// Endpoint config: deleteOn('/posts/{postId}')
public Callout.Params params(Object input) {
    Request request = (Request) input;
    return Callout.Params
        .path('postId', request.postId)
        .header('If-Match', request.etag); // delete only if the post has not changed since it was read
}
```

- A `null` value is skipped, like a query parameter.
- A header set here replaces the [endpoint config](/guide/endpoint-config#headers) header of the same name. Names are compared without regard to case, as HTTP compares them: `content-type` replaces `Content-Type`, and the request carries the name as it was given last.
- A `null` value replaces nothing: the endpoint config header of the same name is still sent.
- Headers that are the same on every call, such as `Content-Type`, belong in the endpoint config.
- On a Named Credential that allows formulas in headers, keep text from users out of headers. See [Formulas and User Input](/guide/api#formulas-and-user-input).

## Body

`body(Object body)` sets the request body:

- A `String` is sent as it is.
- Any other value is serialized with `JSON.serialize()`, `null` fields included.
- On a Named Credential that allows formulas in the body, text from users in the body can read its credentials. See [Formulas and User Input](/guide/api#formulas-and-user-input).

When the input is only the body, skip `Callout.Parameterized`: the input [becomes the body](#input-as-the-body) by the same rules. Call `body()` when the input also fills the path or the query.

To control the JSON, serialize it yourself and pass the string. `FakeApiUpdateUser` takes the user Id for the path and the other fields for the body from one `Request`:

```apex
public Callout.Params params(Object input) {
    Request request = (Request) input;
    return Callout.Params
        .path('userId', request.userId)
        .body(JSON.serialize(request, true)); // true: leave out null fields
}

public class Request {
    public transient Integer userId; // transient: kept out of the JSON body
    public String name;
    public String email;
    public String role;
}
```

### Form

`bodyAsForm(Map<String, Object> fields)` encodes the fields as `application/x-www-form-urlencoded`, the format of OAuth token endpoints and many older APIs. Callout Lib sets no `Content-Type` header, so set it in the [endpoint config](/guide/endpoint-config). Without it, the server does not read the body as form fields:

```apex
// Endpoint config: postOn('/oauth/token').header('Content-Type', 'application/x-www-form-urlencoded')
public Callout.Params params(Object scope) {
    return Callout.Params.bodyAsForm(new Map<String, Object>{ 'grant_type' => 'client_credentials', 'scope' => scope });
}
```

With the scope `read write`, the body is `grant_type=client_credentials&scope=read+write`.

- Names and values are URL-encoded with `EncodingUtil.urlEncode(value, 'UTF-8')`, so a space becomes `+`. Values are converted to text first, see [Values](#values).
- A `null` value is skipped. A `null` map sends an empty body.
- Named Credential merge fields, such as `{!$Credential.TokenApi.clientSecret}`, are URL-encoded like any other value, so Salesforce does not replace them. Let the Named Credential send the client credentials in a header instead.

### Binary and XML

`bodyAsBlob(Blob body)` sends binary content, such as a file, through `HttpRequest.setBodyAsBlob()`. `bodyDocument(Dom.Document body)` sends an XML document through `HttpRequest.setBodyDocument()`. Set the matching `Content-Type` header in the [endpoint config](/guide/endpoint-config):

```apex
// Endpoint config: postOn('/files').header('Content-Type', 'application/pdf')
public Callout.Params params(Object file) {
    return Callout.Params.bodyAsBlob((Blob) file);
}
```

```apex
// Endpoint config: postOn('/orders').header('Content-Type', 'application/xml')
public Callout.Params params(Object order) {
    return Callout.Params.bodyDocument((Dom.Document) order);
}
```

- They need `Callout.Parameterized`, as `bodyAsForm()` does. Without it, the input goes through `body()`.
- A `Blob` passed to `body()` is sent as a JSON string of its base64 value, not as binary.
- A request has one body. When `body()`, `bodyAsForm()`, `bodyAsBlob()` or `bodyDocument()` is called more than once, the last call wins.

## Methods

| Method                                   | What it does                                                                                   |
| ---------------------------------------- | ---------------------------------------------------------------------------------------------- |
| `Callout.Params`                         | Creates empty params.                                                                          |
| `path(String name, Object value)`        | Fills the `{name}` placeholder of the path, URL-encoded. A placeholder without a value throws. |
| `query(String name, Object value)`       | Adds a URL-encoded query parameter. Skips `null` values.                                       |
| `header(String name, String value)`      | Sets a request header for this call. Skips `null` values.                                      |
| `body(Object body)`                      | Sets the body: a `String` as it is, anything else as JSON.                                     |
| `bodyAsForm(Map<String, Object> fields)` | Sets a form-urlencoded body. Skips `null` values.                                              |
| `bodyAsBlob(Blob body)`                  | Sets a binary body.                                                                            |
| `bodyDocument(Dom.Document body)`        | Sets an XML document as the body.                                                              |
