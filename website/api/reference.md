---
outline: [2, 3]
---

# API Reference

Every public type and method of the `Callout` class. Methods marked _not used yet_ are stored but have no effect on the request.

## Static Members

| Member                                  | Returns                  | Description                                                                     |
| --------------------------------------- | ------------------------ | ------------------------------------------------------------------------------- |
| `Callout.EndpointConfig`                | `Callout.EndpointConfig` | A new, empty endpoint config. See [Endpoint Config](/guide/endpoint-config).    |
| `Callout.namedCredential(String name)`  | `Callout.ApiConfig`      | The API config of a facade. See [Orchestrator](/guide/orchestrator#api-config). |
| `Callout.params()`                      | `Callout.Params`         | New, empty request params. See [Request Params](/guide/params).                 |
| `Callout.orgMock(String name)`          | `Callout.OrgMock`        | A new org mock. See [Org Mocks](/guide/org-mocks).                              |
| `Callout.send(Item item)`               | `Object`                 | Sends the endpoint without input. See [Send & Response](/guide/send).           |
| `Callout.send(Item item, Object input)` | `Object`                 | Sends the endpoint with input. See [Send & Response](/guide/send).              |

## Interfaces You Implement

### Callout.Orchestrator

The facade of an external system. See [Orchestrator](/guide/orchestrator).

```apex
public interface Orchestrator {
    ApiConfig config();
}
```

### Callout.Item

One endpoint. See [Callout Item](/guide/item).

```apex
public interface Item {
    EndpointConfig config();
    Orchestrator partOfOrchestrator();
}
```

### Callout.RequestAdapter

Optional. Maps the input of `Callout.send()` to request params. Without it, the input is the body. See [Request Params](/guide/params).

```apex
public interface RequestAdapter {
    Params adapt(Object input);
}
```

### Callout.OrgMockable

Optional. Org mocks for scratch orgs. See [Org Mocks](/guide/org-mocks).

```apex
public interface OrgMockable {
    List<OrgMock> orgMocks();
}
```

## Builders

### Callout.ApiConfig

Returned by `Callout.namedCredential(String name)`.

| Method                              | Description                                     |
| ----------------------------------- | ----------------------------------------------- |
| `description(String text)`          | Describes the system. _Not used yet._           |
| `timeout(Integer timeout)`          | Default timeout for the system. _Not used yet._ |
| `header(String name, String value)` | Default header for the system. _Not used yet._  |

### Callout.EndpointConfig

Returned by `Callout.EndpointConfig`.

| Method                                          | Description                                                    |
| ----------------------------------------------- | -------------------------------------------------------------- |
| `getOn(String path)`                            | `GET` on the path.                                             |
| `postOn(String path)`                           | `POST` on the path.                                            |
| `putOn(String path)`                            | `PUT` on the path.                                             |
| `patchOn(String path)`                          | `PATCH` on the path.                                           |
| `deleteOn(String path)`                         | `DELETE` on the path.                                          |
| `header(String name, String value)`             | Adds a request header. The same name replaces the value.       |
| `timeout(Integer timeout)`                      | Request timeout in milliseconds.                               |
| `compressed()`                                  | Sends the request body in gzip format.                         |
| `clientCertificateName(String certificateName)` | Unique name of the client certificate sent for authentication. |
| `responseType(System.Type type)`                | The type the response body is deserialized into. Required.     |
| `description(String description)`               | Describes the endpoint. _Not used yet._                        |
| `requestType(System.Type type)`                 | The type of the request body. _Not used yet._                  |

### Callout.Params

Returned by `Callout.params()`.

| Method                             | Description                                               |
| ---------------------------------- | --------------------------------------------------------- |
| `path(String name, Object value)`  | Fills the `{name}` placeholder of the path, URL-encoded.  |
| `query(String name, Object value)` | Adds a query parameter, URL-encoded. Skips `null` values. |
| `body(Object body)`                | Request body: a `String` as it is, anything else as JSON. |

### Callout.OrgMock

Returned by `Callout.orgMock(String name)`. Starts with status `200` and no body.

| Method                              | Description                                                |
| ----------------------------------- | ---------------------------------------------------------- |
| `statusCode(Integer statusCode)`    | Sets the status code.                                      |
| `statusCodeOk()`                    | Status `200`.                                              |
| `statusCodeCreated()`               | Status `201`.                                              |
| `statusCodeNotFound()`              | Status `404`.                                              |
| `statusCodeInternalServerError()`   | Status `500`.                                              |
| `body(Object body)`                 | Response body: a `String` as it is, anything else as JSON. |
| `header(String name, String value)` | Sets a response header.                                    |
| `throwsException(Exception error)`  | Throws the exception instead of answering.                 |
| `asDefault()`                       | Makes this org mock answer in scratch orgs.                |
