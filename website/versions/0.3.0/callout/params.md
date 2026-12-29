# Request Params

Put the caller's input into the request: path placeholders, query parameters, headers and the body.

**Example**

```apex
public Endpoint.Params params(Object input) {
    Request request = (Request) input;
    return Endpoint.Params()
        .path('postId', request.postId)
        .header('If-Match', request.etag)
        .body(request);
}
```

## Endpoint.Parameterized

Implement it on the [endpoint](/0.3.0/callout/endpoint). `params()` receives the input of `Callout.send()` and returns the request params. Cast the input to the type that the facade method passes in.

**Signature**

```apex
public interface Parameterized {
    Params params(Object input);
}
```

**Example**

```apex
public with sharing class FakeApiGetPost implements Endpoint.Definition, Endpoint.Parameterized {
    // api() and config()

    public Endpoint.Params params(Object postId) {
        return Endpoint.Params().path('postId', postId);
    }
}
```

An endpoint without `Endpoint.Parameterized` sends its input as the [body](#body). With it, only what `params()` returns is sent.

## path

Fill the `{name}` placeholder of the path.

**Signature**

```apex
Params path(String name, Object value);
```

**Example**

```apex
// Endpoint.GetOn('/users/{name}')
Endpoint.Params().path('name', 'John Smith');
// GET callout:FakeApi/users/John%20Smith
```

- The value is URL-encoded.
- A placeholder without a value throws an `IllegalArgumentException` before anything is sent. A blank value, `.` and `..` throw too, because they would send the request to another path.
- A path param without a placeholder is ignored.

## query

Add a query parameter.

**Signature**

```apex
Params query(String name, Object value);
```

**Example**

```apex
// Endpoint.GetOn('/posts')
Endpoint.Params()
    .query('search', 'apex & lwc')
    .query('author', null)
    .query('page', 1);
// GET callout:FakeApi/posts?search=apex+%26+lwc&page=1
```

- The name and the value are URL-encoded.
- A `null` value is skipped, so optional filters need no `if`.
- A second `query()` with the same name replaces the value.
- Join a list yourself, in the format the external system reads: `String.join(ids, ',')`.

Parameters that are the same on every call to the system belong in the API. See [Query Parameters](/0.3.0/configuration/query-parameters).

## header

Set a header for this call, such as an ETag or an idempotency key.

**Signature**

```apex
Params header(String name, String value);
```

**Example**

```apex
Endpoint.Params().header('If-Match', request.etag);
```

Headers that are the same on every call belong in the endpoint or the API. See [Headers](/0.3.0/configuration/headers).

## body

Set the request body: a `String` as it is, anything else as JSON.

**Signature**

```apex
Params body(Object body);
```

**Example**

```apex
Endpoint.Params().body(request);
```

A request has one body. When several body methods are called, the last one wins. Set the matching `Content-Type` [header](/0.3.0/configuration/headers) on the endpoint.

## bodyAsForm

Send form fields. Names and values are URL-encoded, and `null` values are skipped.

**Signature**

```apex
Params bodyAsForm(Map<String, Object> fields);
```

**Example**

```apex
Endpoint.Params().bodyAsForm(new Map<String, Object>{
    'grant_type' => 'client_credentials',
    'scope' => 'read write'
});
// grant_type=client_credentials&scope=read+write
```

## bodyAsBlob

Send binary content, such as a file. `body()` would send a `Blob` as base64 text.

**Signature**

```apex
Params bodyAsBlob(Blob body);
```

**Example**

```apex
Endpoint.Params().bodyAsBlob(contentVersion.VersionData);
```

## bodyDocument

Send an XML document.

**Signature**

```apex
Params bodyDocument(Dom.Document body);
```

**Example**

```apex
Dom.Document document = new Dom.Document();
document.createRootElement('user', null, null).addTextNode('John Smith');

Endpoint.Params().bodyDocument(document);
```

## Dates and Numbers

Path, query and form values are converted to text:

| Value         | Sent as                                                      |
| ------------- | ------------------------------------------------------------ |
| `Date`        | `2026-12-17`                                                 |
| `Datetime`    | `2026-12-17T10:05:07.000Z`, in GMT                           |
| A number      | Plain digits, such as `0.0000001`, never scientific notation |
| Anything else | `String.valueOf()`                                           |
