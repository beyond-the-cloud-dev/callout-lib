# Endpoint Config

The endpoint config describes the request of one endpoint and the types of its response. The [endpoint](/guide/endpoint) returns it from `config()`:

```apex
public Callout.EndpointConfig config() {
    return Callout.PostOn('/posts')
        .timeout(20000)
        .header('Content-Type', 'application/json')
        .successResponseType(FakeApiCreatePost.Response.class);
}
```

The method and path come first. Everything else is optional and can follow in any order. What every endpoint of the system shares goes in the [API config](/guide/api#api-config).

## Method and Path

| Method                          | HTTP method |
| ------------------------------- | ----------- |
| `Callout.GetOn(String path)`    | `GET`       |
| `Callout.PostOn(String path)`   | `POST`      |
| `Callout.PutOn(String path)`    | `PUT`       |
| `Callout.PatchOn(String path)`  | `PATCH`     |
| `Callout.DeleteOn(String path)` | `DELETE`    |

The path is relative to the URL of the Named Credential. Placeholders in braces, as in `/posts/{postId}`, take their values from the [request params](/guide/params#path).

A fixed query string can stay in the path, such as `Callout.GetOn('/posts?status=published')`. Parameters from [`query()`](/guide/params#query) are added to it.

## Headers

```apex
Callout.PostOn('/posts')
    .header('Accept', 'application/json')
    .header('Content-Type', 'application/json');
```

The [API config](/guide/api#api-config) and the [request params](/guide/params#headers) can set headers too. For the same name, in any case, the request params win over the endpoint config, and the endpoint config wins over the API config. A `null` value is skipped.

::: tip JSON APIs
Callout Lib adds no headers of its own, and Salesforce sends no `Content-Type`, even with a JSON body. Set `Accept: application/json` in the API config, and `Content-Type: application/json` on the endpoints that send a body.
:::

## Timeout

```apex
Callout.GetOn('/posts').timeout(20000);
```

The timeout is in milliseconds, from 1 to 120,000. Without it, the timeout of the API config applies, and without that, the Salesforce default of 10 seconds.

## Response Types

```apex
Callout.PostOn('/posts')
    .successResponseType(FakeApiCreatePost.Response.class)
    .errorResponseType(FakeApiCreatePost.Error.class)
    .responseTypeForCode(409, FakeApiCreatePost.Conflict.class);
```

| Method                                                      | Used for                                                                                                |
| ----------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| `successResponseType(System.Type type)`                     | Status codes below `400`.                                                                               |
| `errorResponseType(System.Type type)`                       | Status codes of `400` and above. Replaces the [type of the API config](/guide/api#error-response-type). |
| `responseTypeForCode(Integer statusCode, System.Type type)` | One status code. Replaces the success or error response type for it.                                    |

A success body comes from [`body()`](/guide/send#the-response), an error body from [`Callout.ErrorResponseException`](/guide/send#error-responses).

- Every type is optional. Without one, `body()` returns `null`.
- For a body without a fixed shape, use `Map<String, Object>.class`, `List<Object>.class` or `Object.class`.
- When a success status code has a type of its own, check the status code before you cast `body()`.

## Other Options

| Method                                                             | What it does                                                                                       |
| ------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------- |
| `compressed()`                                                     | Sends the request body in gzip format. Compressed responses need no option.                        |
| `clientCertificateName(String certificateName)`                    | Sends a client certificate from **Certificate and Key Management** in Setup, by its unique name.   |
| `logAll()`, `logErrors()`, `logNothing()`                          | Which callouts of the endpoint reach your [logger](/guide/logging).                                |
| `muteExceptions()`                                                 | Returns an empty response instead of throwing. See [Mute Exceptions](/guide/send#mute-exceptions). |
| `description(String description)`, `requestType(System.Type type)` | Stored, not used yet.                                                                              |
