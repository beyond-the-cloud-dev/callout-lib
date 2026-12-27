---
outline: [2, 3]
---

# API Reference

Every public type and method of the `Callout` class.

## Static Methods

| Method                                          | Returns                  | Description                                                                                         |
| ----------------------------------------------- | ------------------------ | --------------------------------------------------------------------------------------------------- |
| `Callout.NamedCredential(String name)`          | `Callout.ApiConfig`      | Starts an API config. See [API](/guide/api#api-config).                                             |
| `Callout.GetOn(String path)`                    | `Callout.EndpointConfig` | Starts an endpoint config for `GET`. See [Endpoint Config](/guide/endpoint-config#method-and-path). |
| `Callout.PostOn(String path)`                   | `Callout.EndpointConfig` | The same for `POST`.                                                                                |
| `Callout.PutOn(String path)`                    | `Callout.EndpointConfig` | The same for `PUT`.                                                                                 |
| `Callout.PatchOn(String path)`                  | `Callout.EndpointConfig` | The same for `PATCH`.                                                                               |
| `Callout.DeleteOn(String path)`                 | `Callout.EndpointConfig` | The same for `DELETE`.                                                                              |
| `Callout.Params()`                              | `Callout.Params`         | Starts request params. See [Request Params](/guide/params).                                         |
| `Callout.OrgMock()`                             | `Callout.OrgMock`        | Starts an org mock. See [Org Mocks](/guide/org-mocks).                                              |
| `Callout.send(Endpoint endpoint)`               | `Callout.Response`       | Sends the endpoint without input. See [Send & Response](/guide/send).                               |
| `Callout.send(Endpoint endpoint, Object input)` | `Callout.Response`       | Sends the endpoint with input.                                                                      |
| `Callout.mock(System.Type endpointType)`        | `HttpMock.HttpStubbing`  | Mocks the endpoint. Only in Apex tests. See [Unit Tests](/guide/unit-tests).                        |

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
    Api api();
    EndpointConfig config();
}
```

### Callout.Parameterized

Optional. Maps the input of `Callout.send()` to the request params. See [Request Params](/guide/params).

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

Optional. Receives the result of every logged callout. See [Logging](/guide/logging).

```apex
public interface Logger {
    void log(Result result);
}
```

## Builders

Every method returns the builder, so the calls can be chained.

### Callout.ApiConfig

Applies to every endpoint of the system. See [API Config](/guide/api#api-config).

| Method                                | Description                                                                                        |
| ------------------------------------- | -------------------------------------------------------------------------------------------------- |
| `namedCredential(String name)`        | The Named Credential. `Callout.NamedCredential()` already sets it.                                 |
| `timeout(Integer timeout)`            | Timeout in milliseconds.                                                                           |
| `header(String name, String value)`   | Adds a header. Skips a `null` value.                                                               |
| `errorResponseType(System.Type type)` | The type of the body for status codes of `400` and above.                                          |
| `logAll()`                            | Logs every callout.                                                                                |
| `logErrors()`                         | Logs status codes of `400` and above, and callouts that fail without a response. The default.      |
| `logNothing()`                        | Logs no callout.                                                                                   |
| `muteExceptions()`                    | Returns an empty response instead of throwing. See [Mute Exceptions](/guide/send#mute-exceptions). |
| `description(String text)`            | Describes the system. Not used yet.                                                                |

### Callout.EndpointConfig

Applies to one endpoint, and replaces the same setting of the API config. See [Endpoint Config](/guide/endpoint-config).

| Method                                                      | Description                                                                                        |
| ----------------------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| `timeout(Integer timeout)`                                  | Timeout in milliseconds.                                                                           |
| `header(String name, String value)`                         | Adds a header. Skips a `null` value.                                                               |
| `compressed()`                                              | Sends the request body in gzip format.                                                             |
| `clientCertificateName(String certificateName)`             | The client certificate to send, by its unique name.                                                |
| `successResponseType(System.Type type)`                     | The type of the body for status codes below `400`.                                                 |
| `errorResponseType(System.Type type)`                       | The type of the body for status codes of `400` and above.                                          |
| `responseTypeForCode(Integer statusCode, System.Type type)` | The type of the body for one status code.                                                          |
| `logAll()`                                                  | Logs every callout.                                                                                |
| `logErrors()`                                               | Logs status codes of `400` and above, and callouts that fail without a response.                   |
| `logNothing()`                                              | Logs no callout.                                                                                   |
| `muteExceptions()`                                          | Returns an empty response instead of throwing. See [Mute Exceptions](/guide/send#mute-exceptions). |
| `description(String description)`                           | Describes the endpoint. Not used yet.                                                              |
| `requestType(System.Type type)`                             | The type of the request body. Not used yet.                                                        |

### Callout.Params

See [Request Params](/guide/params).

| Method                                   | Description                                                                       |
| ---------------------------------------- | --------------------------------------------------------------------------------- |
| `path(String name, Object value)`        | Fills the `{name}` placeholder of the path. A placeholder without a value throws. |
| `query(String name, Object value)`       | Adds a query parameter. Skips a `null` value.                                     |
| `header(String name, String value)`      | Sets a header for this call. Skips a `null` value.                                |
| `body(Object body)`                      | The request body: a `String` as it is, anything else as JSON.                     |
| `bodyAsForm(Map<String, Object> fields)` | A form-urlencoded request body. Skips `null` values.                              |
| `bodyAsBlob(Blob body)`                  | A binary request body.                                                            |
| `bodyDocument(Dom.Document body)`        | An XML request body.                                                              |

### Callout.OrgMock

Starts with status `200` and no body. See [Org Mocks](/guide/org-mocks).

| Method                              | Description                                                    |
| ----------------------------------- | -------------------------------------------------------------- |
| `name(String name)`                 | Names the scenario, for people who read the code.              |
| `statusCode(Integer statusCode)`    | Sets the status code.                                          |
| `statusCodeOk()`                    | Status `200`.                                                  |
| `statusCodeCreated()`               | Status `201`.                                                  |
| `statusCodeNotFound()`              | Status `404`.                                                  |
| `statusCodeInternalServerError()`   | Status `500`.                                                  |
| `body(Object body)`                 | The response body: a `String` as it is, anything else as JSON. |
| `header(String name, String value)` | Sets a response header.                                        |
| `throwsException(Exception error)`  | Throws the exception instead of answering.                     |
| `asDefault()`                       | Makes this org mock answer in scratch orgs.                    |

## Results

### Callout.Response

Returned by `Callout.send()`. See [The Response](/guide/send#the-response). Every method returns `null` when an exception was [muted](/guide/send#mute-exceptions).

| Method           | Returns                                                                             |
| ---------------- | ----------------------------------------------------------------------------------- |
| `body()`         | `Object`: the body in its response type, or `null` when it is empty or has no type. |
| `bodyAsMap()`    | `Map<String, Object>`: the body, or `null` when it is empty.                        |
| `bodyAsBlob()`   | `Blob`: the raw body.                                                               |
| `httpResponse()` | `HttpResponse`: the status code, the headers and the raw body.                      |

### Callout.ErrorResponseException

Thrown by `Callout.send()` for a status code of `400` or above. See [Error Responses](/guide/send#error-responses).

| Method         | Returns                                                        |
| -------------- | -------------------------------------------------------------- |
| `statusCode()` | `Integer`: the status code.                                    |
| `error()`      | `Object`: the body in its error response type, or `null`.      |
| `response()`   | `HttpResponse`: the status code, the headers and the raw body. |

### Callout.Result

Passed to your [logger](/guide/logging#the-result).

| Method        | Returns                                                                      |
| ------------- | ---------------------------------------------------------------------------- |
| `endpoint()`  | `Callout.Endpoint`: the endpoint that was sent.                              |
| `request()`   | `HttpRequest`: the request.                                                  |
| `response()`  | `HttpResponse`: the response, or `null` when the callout threw an exception. |
| `exception()` | `Exception`: the exception, or `null` when a response came back.             |
