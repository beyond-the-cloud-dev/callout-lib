# Mute Exceptions

Continue after a failed callout. Use it when the failure must not stop the caller, such as for an analytics event.

**Example**

```apex
public Endpoint.Config config() {
    return Endpoint.PostOn('/events').muteExceptions();
}
```

## muteExceptions

`Callout.send()` returns an empty response instead of throwing a `Callout.ErrorResponseException` or a `CalloutException`. Every method of the empty response returns `null`.

**Signature**

```apex
Callout.ApiConfig muteExceptions(); // All endpoints
Endpoint.Config muteExceptions();   // One endpoint
```

**Standard Apex**

```apex
try {
    HttpResponse response = new Http().send(request);
} catch (CalloutException e) {
    System.debug(LoggingLevel.ERROR, e.getMessage());
}
```

**Callout Lib**

```apex
Endpoint.PostOn('/events').muteExceptions();
```

- An endpoint cannot turn it off when the API turns it on.
- Muted errors still reach your [logger](/0.3.0/advanced/logger).
- To detect a muted error, check `httpResponse()` for `null`. `body()` can be `null` after a success too.

::: warning
Setup errors are muted too, such as a Named Credential that does not exist. Other exceptions are still thrown, such as the one for a missing [path value](/0.3.0/callout/params#path).
:::
