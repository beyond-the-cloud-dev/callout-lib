# Mute Exceptions

Use it when a failed callout must not stop the caller, such as for an analytics event.

## muteExceptions

`Callout.send()` returns an empty response instead of throwing a `Callout.ErrorResponseException` or a `CalloutException`. Every method of the empty response returns `null`, except [`exception()`](#exception).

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
- Muted errors still reach your [logger](/advanced/logger).
- To detect a muted error, check [`exception()`](#exception), not `body()`. The body can be `null` after a success too.

::: warning
Setup errors are muted too, such as a Named Credential that does not exist. Other exceptions are still thrown, such as the one for a missing [path value](/callout/params#path).
:::

## exception

The muted exception, or `null` after a success.

**Signature**

```apex
Exception exception();
```

**Example**

```apex
// FakeApiCallout
public static Callout.Response syncAccount(Account account) {
    return Callout.send(new FakeApiSyncAccount(), account);
}
```

```apex
for (Account account : accounts) {
    Callout.Response response = FakeApiCallout.syncAccount(account);
    account.Sync_Error__c = response.exception()?.getMessage().abbreviate(255);
}

update accounts;
```

After a failure, `Sync_Error__c` holds a message such as:

```text
Status code 400: {"message":"Unknown product"}
Read timed out
```

- After an error status code it is a [`Callout.ErrorResponseException`](/callout/response#callout-errorresponseexception). Cast it to read the status code or the typed error.
- When no response came back, it is a `CalloutException`.
