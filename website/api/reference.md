---
outline: [2, 3]
---

# API Reference

Every public type and method of the `Callout` class. Methods marked _not used yet_ are stored but have no effect on the request.

## Static Members

| Member                                          | Returns                  | Description                                                                                                    |
| ----------------------------------------------- | ------------------------ | -------------------------------------------------------------------------------------------------------------- |
| `Callout.NamedCredential(String name)`          | `Callout.ApiConfig`      | A new API config with the Named Credential every endpoint of the system sends through. See [API](/guide/api).  |
| `Callout.GetOn(String path)`                    | `Callout.EndpointConfig` | A new endpoint config for `GET` on the path. See [Endpoint Config](/guide/endpoint-config#method-and-path).    |
| `Callout.PostOn(String path)`                   | `Callout.EndpointConfig` | A new endpoint config for `POST` on the path. See [Endpoint Config](/guide/endpoint-config#method-and-path).   |
| `Callout.PutOn(String path)`                    | `Callout.EndpointConfig` | A new endpoint config for `PUT` on the path. See [Endpoint Config](/guide/endpoint-config#method-and-path).    |
| `Callout.PatchOn(String path)`                  | `Callout.EndpointConfig` | A new endpoint config for `PATCH` on the path. See [Endpoint Config](/guide/endpoint-config#method-and-path).  |
| `Callout.DeleteOn(String path)`                 | `Callout.EndpointConfig` | A new endpoint config for `DELETE` on the path. See [Endpoint Config](/guide/endpoint-config#method-and-path). |
| `Callout.Params()`                              | `Callout.Params`         | New request params. See [Request Params](/guide/params).                                                       |
| `Callout.OrgMock()`                             | `Callout.OrgMock`        | A new org mock. See [Org Mocks](/guide/org-mocks).                                                             |
| `Callout.mock(System.Type endpointType)`        | `HttpMock.HttpStubbing`  | Mocks the endpoint in tests. See [Unit Tests](/guide/org-mocks#unit-tests).                                    |
| `Callout.send(Endpoint endpoint)`               | `Callout.Response`       | Sends the endpoint without input. See [Send & Response](/guide/send).                                          |
| `Callout.send(Endpoint endpoint, Object input)` | `Callout.Response`       | Sends the endpoint with input. See [Send & Response](/guide/send).                                             |

## Interfaces You Implement

### Callout.Api

The facade of an external system. See [API](/guide/api).

```apex
public interface Api {
    ApiConfig config();
}
```

### Callout.Endpoint

One endpoint. See [Endpoint](/guide/endpoint).

```apex
public interface Endpoint {
    EndpointConfig config();
    Api api();
}
```

### Callout.Parameterized

Optional. `params()` maps the input of `Callout.send()` to the request params. Without it, the input is the body. See [Request Params](/guide/params).

```apex
public interface Parameterized {
    Params params(Object input);
}
```

### Callout.OrgMockable

Optional. Org mocks for scratch orgs. See [Org Mocks](/guide/org-mocks).

```apex
public interface OrgMockable {
    List<OrgMock> orgMocks();
}
```

### Callout.Logger

Optional. Receives the result of every logged callout. Callout Lib finds the class in the org, so keep one. See [Logging](/guide/logging).

```apex
public interface Logger {
    void log(Result result);
}
```

`log()` receives a `Callout.Result`, which Callout Lib implements:

| Method        | Returns                                                           |
| ------------- | ----------------------------------------------------------------- |
| `endpoint()`  | `Callout.Endpoint`: the endpoint that was sent.                   |
| `request()`   | `HttpRequest`: the request as sent.                               |
| `response()`  | `HttpResponse`: the response, or `null` when `Http.send()` threw. |
| `exception()` | `Exception`: the exception `Http.send()` threw, or `null`.        |

## Responses

### Callout.Response

Returned by `Callout.send()`. See [The Response](/guide/send#the-response).

| Method           | Returns                                                                                                                                                 |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `body()`         | `Object`: the body deserialized into the response type of the status code, or `null` when the body is empty or no type is set.                          |
| `bodyAsMap()`    | `Map<String, Object>`: the body deserialized with `JSON.deserializeUntyped()`, or `null` when the body is empty. A JSON array throws a `TypeException`. |
| `bodyAsBlob()`   | `Blob`: the raw body.                                                                                                                                   |
| `httpResponse()` | `HttpResponse`: the response, with the status code, the headers and the raw body.                                                                       |

When the endpoint or its API [mutes exceptions](/guide/send#mute-exceptions), a failed callout returns a `Callout.Response` whose methods all return `null`.

## Builders

### Callout.ApiConfig

Returned by `Callout.NamedCredential()`. Every method returns the API config, so the calls can be chained.

| Method                                | Description                                                                                                                                                                                                |
| ------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `namedCredential(String name)`        | The Named Credential every endpoint of the system sends through. Required.                                                                                                                                 |
| `description(String text)`            | Describes the system. _Not used yet._                                                                                                                                                                      |
| `timeout(Integer timeout)`            | Timeout of every endpoint of the system, in milliseconds. The `timeout()` of an endpoint config replaces it. See [Timeout and Headers](/guide/api#timeout-and-headers).                                    |
| `header(String name, String value)`   | Header on every request of the system. A header with the same name, in any case, in the endpoint config or the request params replaces it. Skips `null` values.                                            |
| `errorResponseType(System.Type type)` | The type the error bodies of every endpoint are deserialized into. See [Error Response Type](/guide/api#error-response-type).                                                                              |
| `logAll()`                            | Logs every callout of the system. See [Logging](/guide/logging).                                                                                                                                           |
| `logErrors()`                         | Logs only errors: a status code of `400` and above, and an exception from `Http.send()`. The default.                                                                                                      |
| `logNothing()`                        | Logs no callout of the system.                                                                                                                                                                             |
| `muteExceptions()`                    | `Callout.send()` returns an empty `Callout.Response` instead of throwing `Callout.ErrorResponseException` or a `CalloutException`, for every endpoint. See [Mute Exceptions](/guide/send#mute-exceptions). |

### Callout.EndpointConfig

Returned by `Callout.GetOn()`, `PostOn()`, `PutOn()`, `PatchOn()` and `DeleteOn()`. Every method returns the endpoint config, so the calls can be chained.

| Method                                                      | Description                                                                                                                        |
| ----------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| `getOn(String path)`                                        | `GET` on the path.                                                                                                                 |
| `postOn(String path)`                                       | `POST` on the path.                                                                                                                |
| `putOn(String path)`                                        | `PUT` on the path.                                                                                                                 |
| `patchOn(String path)`                                      | `PATCH` on the path.                                                                                                               |
| `deleteOn(String path)`                                     | `DELETE` on the path.                                                                                                              |
| `header(String name, String value)`                         | Adds a request header. The same name, in any case, replaces the value. Skips `null` values.                                        |
| `timeout(Integer timeout)`                                  | Request timeout in milliseconds.                                                                                                   |
| `compressed()`                                              | Sends the request body in gzip format.                                                                                             |
| `clientCertificateName(String certificateName)`             | Unique name of the client certificate sent for authentication.                                                                     |
| `successResponseType(System.Type type)`                     | The type the body of a status code below `400` is deserialized into.                                                               |
| `errorResponseType(System.Type type)`                       | The type the body of a status code of `400` and above is deserialized into. Replaces the one of the API config.                    |
| `responseTypeForCode(Integer statusCode, System.Type type)` | The type the body of one status code is deserialized into. Replaces the success or error response type.                            |
| `logAll()`                                                  | Logs every callout of the endpoint. Replaces the logging setting of the API config.                                                |
| `logErrors()`                                               | Logs only errors. Replaces the logging setting of the API config.                                                                  |
| `logNothing()`                                              | Logs no callout of the endpoint. Replaces the logging setting of the API config.                                                   |
| `muteExceptions()`                                          | `Callout.send()` returns an empty `Callout.Response` instead of throwing `Callout.ErrorResponseException` or a `CalloutException`. |
| `description(String description)`                           | Describes the endpoint. _Not used yet._                                                                                            |
| `requestType(System.Type type)`                             | The type of the request body. _Not used yet._                                                                                      |

### Callout.Params

Returned by `Callout.Params()`. Every method returns the params, so the calls can be chained.

| Method                                   | Description                                                                                                                                                                          |
| ---------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `path(String name, Object value)`        | Fills the `{name}` placeholder of the path, URL-encoded with a space as `%20`. A placeholder without a value, or with a blank, `.` or `..` value, throws `IllegalArgumentException`. |
| `query(String name, Object value)`       | Adds a query parameter, name and value URL-encoded. Skips `null` values. See [Values](/guide/params#values).                                                                         |
| `header(String name, String value)`      | Request header for this call. Replaces the endpoint config header of the same name, in any case. Skips `null` values.                                                                |
| `body(Object body)`                      | Request body: a `String` as it is, anything else as JSON.                                                                                                                            |
| `bodyAsForm(Map<String, Object> fields)` | Form-urlencoded request body: names and values URL-encoded and joined with `&`. Skips `null` values. See [Form](/guide/params#form).                                                 |
| `bodyAsBlob(Blob body)`                  | Binary request body, sent with `setBodyAsBlob()`.                                                                                                                                    |
| `bodyDocument(Dom.Document body)`        | XML request body, sent with `setBodyDocument()`.                                                                                                                                     |

### Callout.OrgMock

Returned by `Callout.OrgMock()`. Starts with status `200` and no body.

| Method                              | Description                                                |
| ----------------------------------- | ---------------------------------------------------------- |
| `name(String name)`                 | Names the scenario.                                        |
| `statusCode(Integer statusCode)`    | Sets the status code.                                      |
| `statusCodeOk()`                    | Status `200`.                                              |
| `statusCodeCreated()`               | Status `201`.                                              |
| `statusCodeNotFound()`              | Status `404`.                                              |
| `statusCodeInternalServerError()`   | Status `500`.                                              |
| `body(Object body)`                 | Response body: a `String` as it is, anything else as JSON. |
| `header(String name, String value)` | Sets a response header.                                    |
| `throwsException(Exception error)`  | Throws the exception instead of answering.                 |
| `asDefault()`                       | Makes this org mock answer in scratch orgs.                |

## Exceptions

### Callout.ErrorResponseException

Thrown by `Callout.send()` for a status code of `400` and above, unless the endpoint or its API [mutes exceptions](/guide/send#mute-exceptions). See [Error Responses](/guide/send#error-responses).

| Method         | Returns                                                                               |
| -------------- | ------------------------------------------------------------------------------------- |
| `statusCode()` | `Integer`: the status code of the response.                                           |
| `error()`      | `Object`: the body deserialized into the response type of the status code, or `null`. |
| `response()`   | `HttpResponse`: the response, with the raw body and the headers.                      |
