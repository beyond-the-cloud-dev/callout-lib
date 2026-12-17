# Endpoint Config

The endpoint config describes the request of one endpoint. `config()` of an [endpoint](/guide/endpoint) builds it with `Callout.EndpointConfig`:

```apex
public Callout.EndpointConfig config() {
    return Callout.EndpointConfig
        .postOn('/posts')
        .description('Creates a post.')
        .timeout(20000)
        .header('Content-Type', 'application/json')
        .successResponseType(FakeApiCreatePost.Response.class)
        .requestType(FakeApiCreatePost.Request.class);
}
```

`Callout.EndpointConfig` returns a new endpoint config on every access. The methods can be chained in any order.

What every endpoint of the facade shares, such as the Named Credential, goes in the [API config](/guide/api#api-config).

## Method and Path

| Method                  | HTTP method |
| ----------------------- | ----------- |
| `getOn(String path)`    | `GET`       |
| `postOn(String path)`   | `POST`      |
| `putOn(String path)`    | `PUT`       |
| `patchOn(String path)`  | `PATCH`     |
| `deleteOn(String path)` | `DELETE`    |

Every endpoint config needs one of them: without it, `Callout.send()` throws an `IllegalArgumentException`. When more than one is called, the last one wins.

`HEAD` and `TRACE` are not available.

The path is relative to the URL of the Named Credential and starts with `/`; Callout Lib adds the `/` when it is missing. Placeholders in braces, such as `{postId}`, take their values from the [request params](/guide/params#path):

```apex
Callout.EndpointConfig.getOn('/posts/{postId}');
Callout.EndpointConfig.putOn('/users/{userId}');
Callout.EndpointConfig.patchOn('/users/{userId}');
```

A placeholder without a value throws an `IllegalArgumentException` before anything is sent. See [Request Params](/guide/params#path).

A fixed query string can stay in the path, such as `getOn('/posts?status=published')`. The parameters of [`query()`](/guide/params#query) are appended to it with `&`.

## Headers

```apex
Callout.EndpointConfig
    .getOn('/posts')
    .header('Content-Type', 'application/json')
    .header('Accept', 'application/json');
```

Callout Lib sets no headers of its own, not even `Content-Type`. Call `header()` once per header; a second call with the same name replaces the value. Names are compared without regard to case, so `accept` replaces `Accept`. A `null` value is skipped. The endpoint config headers come after the [API config headers](/guide/api#timeout-and-headers) and replace those with the same name. For a header that changes from call to call, use [`header()` of the request params](/guide/params#headers). It replaces the endpoint config header of the same name.

::: tip Accept and Content-Type
Without these headers, Salesforce sends `Accept: text/html, image/gif, image/jpeg, */*; q=0.2` and no `Content-Type`, even for a JSON body. An API that picks the format from `Accept` can answer with HTML or XML, and one that checks `Content-Type` can reject the body. For a JSON API, set `Accept: application/json` in the [API config](/guide/api#timeout-and-headers) and `Content-Type: application/json` on the endpoints that send a body.
:::

## Timeout

```apex
Callout.EndpointConfig.getOn('/posts').timeout(20000);
```

The timeout is in milliseconds and is passed to `HttpRequest.setTimeout()`. Salesforce accepts 1 to 120,000 milliseconds. Without it, the [timeout of the API config](/guide/api#timeout-and-headers) applies, and without that, the Salesforce default of 10 seconds.

## Compression

```apex
Callout.EndpointConfig.postOn('/documents').compressed();
```

`compressed()` sends the request body in gzip format, through `HttpRequest.setCompressed(true)`. Without it, the body is not compressed. Use it only when the system accepts gzip request bodies.

Compressed responses need no option: Salesforce recognizes the format and uncompresses the body before Callout Lib deserializes it.

## Client Certificate

```apex
Callout.EndpointConfig.postOn('/users').clientCertificateName('SAP_Client');
```

When the system requires a client certificate for authentication, pass the unique name of a certificate from **Certificate and Key Management** in Setup. Callout Lib passes it to `HttpRequest.setClientCertificateName()`.

A Named Credential can hold a client certificate too, for every endpoint of the system. Use this option when only some endpoints need one.

## Response Types

```apex
Callout.EndpointConfig
    .postOn('/posts')
    .successResponseType(FakeApiCreatePost.Response.class)
    .errorResponseType(FakeApiCreatePost.Error.class)
    .responseTypeForCode(409, FakeApiCreatePost.Conflict.class);
```

The response body is deserialized with `JSON.deserialize()` into the type of its status code:

| Method                                                      | Status codes                                                                                                                                                 |
| ----------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `successResponseType(System.Type type)`                     | Below `400`. [`body()`](/guide/send#the-response) returns it.                                                                                                |
| `errorResponseType(System.Type type)`                       | `400` and above. The body comes with `Callout.ErrorResponseException`. Replaces the [error response type of the API config](/guide/api#error-response-type). |
| `responseTypeForCode(Integer statusCode, System.Type type)` | The one status code. Replaces the success or error response type for it. Call it once per status code.                                                       |

`Map<String, Object>`, `List<Object>` and `Object` are deserialized with `JSON.deserializeUntyped()` instead, because `JSON.deserialize()` does not accept them. Use them for a body without a fixed shape.

Every type is optional. Without a type, or with an empty body, `body()` returns `null`, so an endpoint that answers without a body, such as `204 No Content`, needs no success response type. `bodyAsMap()`, `bodyAsBlob()` and `httpResponse()` need no type at all. See [Send & Response](/guide/send#the-response).

A success status code with a type of its own, such as `202 Accepted` with a job instead of the created record, returns that type from `body()`. A facade method that casts the body to the success response type fails on it, unless the two types share a parent class. Check `httpResponse().getStatusCode()` before the cast to tell them apart.

## Logging

```apex
Callout.EndpointConfig.postOn('/oauth/token').logNothing();
```

| Method         | Logged                                                                 |
| -------------- | ---------------------------------------------------------------------- |
| `logAll()`     | Every callout of the endpoint.                                         |
| `logErrors()`  | A status code of `400` and above, and an exception from `Http.send()`. |
| `logNothing()` | No callout of the endpoint.                                            |

The setting replaces the [one of the API config](/guide/api#logging). Without either, `logErrors()` applies. See [Logging](/guide/logging).

## Mute Exceptions

```apex
Callout.EndpointConfig.postOn('/events').muteExceptions();
```

`Callout.send()` returns an empty response instead of throwing `Callout.ErrorResponseException` or a `CalloutException`: all its methods return `null`. See [Mute Exceptions](/guide/send#mute-exceptions).

## Description and Request Type

```apex
Callout.EndpointConfig
    .postOn('/posts')
    .description('Creates a post.')
    .requestType(FakeApiCreatePost.Request.class);
```

Both describe the endpoint and are stored with the endpoint config. `Callout.send()` does not use them yet.

## Methods

| Method                                                      | Used when sending                                                               |
| ----------------------------------------------------------- | ------------------------------------------------------------------------------- |
| `getOn(String path)`                                        | Yes: `GET` and the path                                                         |
| `postOn(String path)`                                       | Yes: `POST` and the path                                                        |
| `putOn(String path)`                                        | Yes: `PUT` and the path                                                         |
| `patchOn(String path)`                                      | Yes: `PATCH` and the path                                                       |
| `deleteOn(String path)`                                     | Yes: `DELETE` and the path                                                      |
| `header(String name, String value)`                         | Yes: set on the request                                                         |
| `timeout(Integer timeout)`                                  | Yes: set on the request, in milliseconds                                        |
| `compressed()`                                              | Yes: the request body is sent in gzip format                                    |
| `clientCertificateName(String certificateName)`             | Yes: set on the request                                                         |
| `successResponseType(System.Type type)`                     | Yes: the type the body of a status code below `400` is deserialized into        |
| `errorResponseType(System.Type type)`                       | Yes: the type the body of a status code of `400` and above is deserialized into |
| `responseTypeForCode(Integer statusCode, System.Type type)` | Yes: the type the body of one status code is deserialized into                  |
| `logAll()`                                                  | Yes: every callout of the endpoint is logged                                    |
| `logErrors()`                                               | Yes: errors of the endpoint are logged                                          |
| `logNothing()`                                              | Yes: no callout of the endpoint is logged                                       |
| `muteExceptions()`                                          | Yes: `Callout.send()` returns an empty response instead of throwing             |
| `description(String description)`                           | Not yet                                                                         |
| `requestType(System.Type type)`                             | Not yet                                                                         |
