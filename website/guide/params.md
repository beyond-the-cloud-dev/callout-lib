# Request Params

Request params carry the caller's input into the request: path placeholders, query parameters, headers and the body.

## Input as the Body

When the endpoint does not implement `Callout.Parameterized`, the input of `Callout.send()` becomes the request body. A `String` is sent as it is, anything else as JSON:

```apex
Callout.send(new FakeApiCreatePost(), request);
```

`Callout.send(endpoint)` without input sends no body.

## Parameterized Endpoints

To use the input anywhere else, implement `Callout.Parameterized`. `params()` receives the input and returns the request params:

```apex
public with sharing class FakeApiGetPost implements Callout.Endpoint, Callout.Parameterized {
    // config() and api()

    public Callout.Params params(Object postId) {
        return Callout.Params().path('postId', postId);
    }
}
```

The input is an `Object`. Cast it to the type that the facade method passes in, such as the endpoint's `Request` class.

The input is then no longer sent as the body. Call [`body()`](#body) when the request needs one.

## Path

`path(String name, Object value)` fills the `{name}` placeholder of the path:

```apex
// Endpoint config: Callout.DeleteOn('/posts/{postId}')
Callout.Params().path('postId', 42);
// DELETE callout:FakeApi/posts/42
```

- The value is URL-encoded: `John Smith` becomes `John%20Smith`.
- A placeholder without a value throws an `IllegalArgumentException` before anything is sent. A blank value, `.` and `..` throw too, because they would send the request to another path.
- A path param without a placeholder is ignored.

## Query

`query(String name, Object value)` adds a query parameter:

```apex
public Callout.Params params(Object input) {
    Request request = (Request) input;
    return Callout.Params()
        .query('search', request.keyword)
        .query('author', request.author)
        .query('page', request.page);
}
// GET callout:FakeApi/posts?search=apex&page=1
```

- Names and values are URL-encoded.
- A `null` value is skipped, so optional filters need no `if`.
- A name is sent once. A second `query()` with the same name replaces the value.

## Values

Path, query and [form](#form) values are converted to text:

| Value         | Sent as                                                      |
| ------------- | ------------------------------------------------------------ |
| `Date`        | `2026-12-17`                                                 |
| `Datetime`    | `2026-12-17T10:05:07.000Z`, in GMT                           |
| A number      | Plain digits, such as `0.0000001`, never scientific notation |
| Anything else | `String.valueOf()`                                           |

Join a list yourself, in the format the API reads:

```apex
Callout.Params().query('ids', String.join(request.ids, ','));
```

## Headers

`header(String name, String value)` sets a header for this call, such as an ETag or an idempotency key:

```apex
Callout.Params()
    .path('postId', request.postId)
    .header('If-Match', request.etag);
```

It replaces the header of the same name in the [endpoint config](/guide/endpoint-config#headers). A `null` value is skipped. Headers that are the same on every call belong in the endpoint config.

## Body

| Method                                   | Sends                                                                        |
| ---------------------------------------- | ---------------------------------------------------------------------------- |
| `body(Object body)`                      | A `String` as it is, anything else as JSON.                                  |
| `bodyAsForm(Map<String, Object> fields)` | Form fields. See [Form](#form).                                              |
| `bodyAsBlob(Blob body)`                  | Binary content, such as a file. `body()` would send a `Blob` as base64 text. |
| `bodyDocument(Dom.Document body)`        | An XML document.                                                             |

Set the matching `Content-Type` header in the [endpoint config](/guide/endpoint-config#headers). A request has one body: when these methods are called more than once, the last call wins.

One `Request` can fill both the path and the body:

```apex
public Callout.Params params(Object input) {
    Request request = (Request) input;
    return Callout.Params()
        .path('userId', request.userId)
        .body(JSON.serialize(request, true)); // true: leave out null fields
}

public class Request {
    public transient Integer userId; // transient: kept out of the JSON
    public String name;
    public String email;
}
```

### Form

```apex
// Endpoint config: Callout.PostOn('/oauth/token').header('Content-Type', 'application/x-www-form-urlencoded')
public Callout.Params params(Object scope) {
    return Callout.Params().bodyAsForm(new Map<String, Object>{ 'grant_type' => 'client_credentials', 'scope' => scope });
}
```

Names and values are URL-encoded, and `null` values are skipped.

Named Credential formulas, such as `{!$Credential.TokenApi.clientSecret}`, do not work in a form, because they are URL-encoded too. Let the Named Credential send the client credentials in a [header](/guide/api#secrets).
