# Endpoint Config

The endpoint config describes the request of one endpoint. `config()` of an [endpoint](/guide/endpoint) builds it with `Callout.EndpointConfig`:

```apex
public Callout.EndpointConfig config() {
    return Callout.EndpointConfig
        .postOn('/posts')
        .description('Creates a post.')
        .timeout(20000)
        .header('Content-Type', 'application/json')
        .responseType(FakeApiCreatePost.Response.class)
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

Every endpoint config needs one of them. When more than one is called, the last one wins.

`HEAD` and `TRACE` are not available: their responses carry no JSON body, and `Callout.send()` deserializes every response body. See [Send & Response](/guide/send#the-response).

The path is relative to the URL of the Named Credential and starts with `/`. Placeholders in braces, such as `{postId}`, take their values from the [request params](/guide/params#path):

```apex
Callout.EndpointConfig.getOn('/posts/{postId}');
Callout.EndpointConfig.putOn('/users/{userId}');
Callout.EndpointConfig.patchOn('/users/{userId}');
```

Keep query strings out of the path. Callout Lib appends query parameters with `?`, so add them with [`query()`](/guide/params#query).

## Headers

```apex
Callout.EndpointConfig
    .getOn('/posts')
    .header('Content-Type', 'application/json')
    .header('Accept', 'application/json');
```

Callout Lib sets no headers of its own, not even `Content-Type`. Call `header()` once per header; a second call with the same name replaces the value. For a header that changes from call to call, use [`header()` of the request params](/guide/params#headers). It replaces the endpoint config header of the same name.

## Timeout

```apex
Callout.EndpointConfig.getOn('/posts').timeout(20000);
```

The timeout is in milliseconds and is passed to `HttpRequest.setTimeout()`. Salesforce accepts 1 to 120,000 milliseconds. Without it, the Salesforce default of 10 seconds applies.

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

## Response Type

```apex
Callout.EndpointConfig.getOn('/posts/{postId}').responseType(FakeApiGetPost.Response.class);
```

The response body is deserialized into this type with `JSON.deserialize()`. Every endpoint config needs it. See [Send & Response](/guide/send).

## Description and Request Type

```apex
Callout.EndpointConfig
    .postOn('/posts')
    .description('Creates a post.')
    .requestType(FakeApiCreatePost.Request.class);
```

Both describe the endpoint and are stored with the endpoint config. `Callout.send()` does not use them yet.

## Methods

| Method                                          | Used when sending                                    |
| ----------------------------------------------- | ---------------------------------------------------- |
| `getOn(String path)`                            | Yes: `GET` and the path                              |
| `postOn(String path)`                           | Yes: `POST` and the path                             |
| `putOn(String path)`                            | Yes: `PUT` and the path                              |
| `patchOn(String path)`                          | Yes: `PATCH` and the path                            |
| `deleteOn(String path)`                         | Yes: `DELETE` and the path                           |
| `header(String name, String value)`             | Yes: set on the request                              |
| `timeout(Integer timeout)`                      | Yes: set on the request, in milliseconds             |
| `compressed()`                                  | Yes: the request body is sent in gzip format         |
| `clientCertificateName(String certificateName)` | Yes: set on the request                              |
| `responseType(System.Type type)`                | Yes: the type the response body is deserialized into |
| `description(String description)`               | Not yet                                              |
| `requestType(System.Type type)`                 | Not yet                                              |
