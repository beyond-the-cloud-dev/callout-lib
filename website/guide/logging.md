# Logging

Callout Lib passes the result of a callout to a logger: one class of your own that implements `Callout.Logger`. By default only errors reach it. The API config and the endpoint config can log every callout instead, or none.

## Create a Logger

```apex
public interface Logger {
    void log(Result result);
}
```

Implement it in one top-level class:

```apex
public with sharing class CalloutDebugLogger implements Callout.Logger {
    public void log(Callout.Result result) {
        HttpRequest request = result.request();
        HttpResponse response = result.response();

        if (response == null) {
            System.debug(LoggingLevel.ERROR, request.getMethod() + ' ' + request.getEndpoint() + ' failed: ' + result.exception().getMessage());
            return;
        }

        System.debug(LoggingLevel.INFO, request.getMethod() + ' ' + request.getEndpoint() + ' returned ' + response.getStatusCode());
    }
}
```

```text
GET callout:FakeApi/posts/999999 returned 404
GET callout:FakeApi/posts/1 failed: Read timed out
```

The logger needs no registration. Callout Lib finds it:

- It queries `ApexTypeImplementor` for a concrete class that implements `Callout.Logger` and creates it with `Type.newInstance()`. The class needs a constructor without parameters.
- Inner classes are not found: `ApexTypeImplementor` lists top-level classes only.
- Keep one logger in the org. With several, Callout Lib takes the first one the query returns, and that order is not defined.
- Without a logger, nothing is logged and `Callout.send()` works as usual.
- The query runs once per transaction, the first time a callout is logged. A transaction that logs nothing does not run it.

## What Is Logged

The logging setting decides which callouts reach the logger:

| Setting                    | Status code below `400` | Status code `400` and above | Exception from `Http.send()` |
| -------------------------- | ----------------------- | --------------------------- | ---------------------------- |
| `logErrors()`, the default | Not logged              | Logged                      | Logged                       |
| `logAll()`                 | Logged                  | Logged                      | Logged                       |
| `logNothing()`             | Not logged              | Not logged                  | Not logged                   |

`Http.send()` throws a `CalloutException` when the callout fails without a response, such as on a read timeout.

Only callouts are logged. An [org mock](/guide/org-mocks) answer is not, because nothing is sent. In Apex tests, a response from [`Callout.mock()`](/guide/org-mocks#unit-tests) is logged like a real one, and the logger of the org receives it.

## Configure Logging

Set the logging of every endpoint of a system in the [API config](/guide/api#logging):

```apex
public Callout.ApiConfig config() {
    return Callout.ApiConfig.namedCredential('FakeApi').logAll();
}
```

Set it for one endpoint in the [endpoint config](/guide/endpoint-config#logging):

```apex
public Callout.EndpointConfig config() {
    return Callout.EndpointConfig.postOn('/oauth/token').logNothing();
}
```

The endpoint config wins over the API config. Without a setting in either, errors are logged:

| API config     | Endpoint config | Logged        |
| -------------- | --------------- | ------------- |
| None           | None            | Errors        |
| `logAll()`     | None            | Every callout |
| `logAll()`     | `logErrors()`   | Errors        |
| `logAll()`     | `logNothing()`  | Nothing       |
| `logNothing()` | `logAll()`      | Every callout |

When one config calls more than one of these methods, the last call wins.

Typical cases:

- **`logAll()` on the API config:** an audit trail of every call to the system, or a new integration whose traffic you want to see.
- **`logErrors()` on an endpoint config:** one busy endpoint, such as a status poll, of a system that logs every callout.
- **`logNothing()` on an endpoint config:** an endpoint whose request or response carries secrets, such as a token request, because the logger receives the bodies. Or an endpoint where a status code of `400` or above is a normal answer, such as a lookup that returns `404` for an unknown record.

## The Result

`log()` receives a `Callout.Result`, which Callout Lib implements:

```apex
public interface Result {
    Endpoint endpoint();
    HttpRequest request();
    HttpResponse response();
    Exception exception();
}
```

| Method        | Returns                                                                                                                                                                                          |
| ------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `endpoint()`  | The endpoint that was sent, such as a `FakeApiGetPost`.                                                                                                                                          |
| `request()`   | The `HttpRequest` as sent. Its endpoint is the `callout:` URL, such as `callout:FakeApi/posts/1`. Salesforce adds the URL and the authentication of the Named Credential, so they are not in it. |
| `response()`  | The `HttpResponse`, with the status code, the headers and the raw body. `null` when `Http.send()` threw an exception.                                                                            |
| `exception()` | The exception `Http.send()` threw. `null` when a response came back.                                                                                                                             |

The logger runs before the body is deserialized, so it always gets the raw body.

## When the Logger Runs

`log()` runs right after the callout, in the same transaction, before `Callout.send()` returns or throws:

- **No callout after DML.** Salesforce allows no callout after uncommitted DML in the same transaction. A logger that inserts a record makes the next callout of the transaction fail with `You have uncommitted work pending`. Keep the results in memory and save them after the last callout.
- **Rollback.** When `Callout.send()` throws and nothing catches the exception, the transaction rolls back, with the records the logger inserted. Platform events with the Publish Immediately behavior are published anyway.
- **Logger exceptions.** An exception thrown in `log()`, such as a `NullPointerException`, reaches the caller of `Callout.send()`.

## Muted Exceptions

[`muteExceptions()`](/guide/send#mute-exceptions) does not change what is logged. `Callout.send()` returns an empty response instead of throwing, and the logging setting still decides whether the error reaches the logger. With the default `logErrors()`, a muted error is logged, so it does not go unnoticed.
