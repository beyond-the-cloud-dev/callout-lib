# Logging

Callout Lib passes failed callouts to a logger: one class of your own that implements `Callout.Logger`. Without a logger, nothing is logged.

## Create a Logger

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

The logger needs no registration. Callout Lib finds the class in the org:

- The class needs a constructor without parameters.
- Keep one logger in the org. With several, it is not defined which one is used.
- With the [unlocked package](/installation#use-the-package), declare it `global`. A `public` logger is ignored.

## The Result

`log()` receives a `Callout.Result`:

| Method        | Returns                                                                                                            |
| ------------- | ------------------------------------------------------------------------------------------------------------------ |
| `endpoint()`  | The endpoint that was sent, such as a `FakeApiGetPost`.                                                            |
| `request()`   | The `HttpRequest`. Its endpoint is the `callout:` URL, without the URL and authentication of the Named Credential. |
| `response()`  | The `HttpResponse`, or `null` when the callout threw an exception.                                                 |
| `exception()` | The exception, or `null` when a response came back.                                                                |

## Choose What Is Logged

| Setting                    | What is logged                                                              |
| -------------------------- | --------------------------------------------------------------------------- |
| `logErrors()`, the default | Status codes of `400` and above, and callouts that fail without a response. |
| `logAll()`                 | Every callout.                                                              |
| `logNothing()`             | Nothing.                                                                    |

Set it for the whole system in the [API config](/guide/api#api-config), or for one endpoint in the [endpoint config](/guide/endpoint-config#other-options). The endpoint config wins:

```apex
// API config: log every callout of the system
return Callout.NamedCredential('FakeApi').logAll();

// Endpoint config: except the token request, because its body holds secrets
return Callout.PostOn('/oauth/token').logNothing();
```

- [Muted](/guide/send#mute-exceptions) errors are logged like any other.
- [Org mock](/guide/org-mocks) answers are not logged, because nothing is sent.
- In Apex tests, [mocked](/guide/unit-tests) callouts are logged like real ones.

## When the Logger Runs

`log()` runs right after the callout, in the same transaction:

- **No callout after DML.** A logger that inserts a record makes the next callout fail with `You have uncommitted work pending`. Keep the results in memory, and save them after the last callout.
- **Rollback.** When nothing catches the exception from `Callout.send()`, the records that the logger inserted are rolled back. Platform events that publish immediately are not.
- **Logger exceptions.** An exception thrown in `log()` reaches the caller of `Callout.send()`.
