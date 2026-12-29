# Logger

Receive every failed callout in one class of your own, to write it to the debug log, save a record or publish an event.

Create a class that implements `Callout.Logger`. No registration is needed, Callout Lib finds the class in the org. Without one, nothing is logged.

**Signature**

```apex
public interface Logger {
    void log(Result result);
}
```

**Example**

```apex
public with sharing class CalloutDebugLogger implements Callout.Logger {
    public void log(Callout.Result result) {
        HttpRequest request = result.request();
        String message = request.getMethod() + ' ' + request.getEndpoint();

        if (result.response() == null) {
            message += ' failed: ' + result.exception().getMessage();
        } else {
            message += ' returned ' + result.response().getStatusCode();
        }

        System.debug(LoggingLevel.ERROR, message);
    }
}
```

```text
GET callout:FakeApi/posts/999999 returned 404
GET callout:FakeApi/posts/1 failed: Read timed out
```

- The class needs a constructor without parameters.
- Keep one logger in the org. With several, it is not defined which one is used.
- With the [unlocked package](/installation#install-via-unlocked-package), declare it `global`. A `public` logger is ignored.

## Callout.Result

**Signatures**

```apex
Endpoint.Definition endpoint(); // The endpoint that was sent
HttpRequest request();          // The request
HttpResponse response();        // null when the callout threw an exception
Exception exception();          // null when a response came back
```

The endpoint of the request is the `callout:` URL, without the URL and the authentication of the Named Credential.

## What Is Logged

**Signatures**

```apex
// Error status codes, and callouts without a response. The default
Callout.ApiConfig logErrors();
Endpoint.Config logErrors();

// Every callout
Callout.ApiConfig logAll();
Endpoint.Config logAll();

// Nothing
Callout.ApiConfig logNothing();
Endpoint.Config logNothing();
```

**Example**

```apex
// API: log every callout of the system
Callout.NamedCredential('FakeApi').logAll();

// Endpoint: except the token request, because its body holds secrets
Endpoint.PostOn('/oauth/token').logNothing();
```

- The endpoint wins over the API.
- Every status code outside `200` to `299` is an error, unless you [change it](/configuration/status-codes).
- [Muted](/advanced/mute-exceptions) errors are logged like any other.
- [Org mocks](/mocking/org-mocks) are not logged, because nothing is sent.
- In Apex tests, [mocked](/mocking/unit-tests) callouts are logged like real ones.

## When the Logger Runs

`log()` runs right after the callout, in the same transaction:

- **DML in the logger** makes the next callout fail with `You have uncommitted work pending`. Keep the results in memory, and save them after the last callout.
- **A rollback** also removes the records that the logger inserted, for example when nothing catches the exception from `Callout.send()`. Platform events that publish immediately stay.
- **An exception in the logger** reaches the caller of `Callout.send()`.
