# Mute Exceptions

Continue after a failed callout. Use it when the failure must not stop the caller, such as for an analytics event.

**Example**

```apex
public Endpoint.Config config() {
    return Endpoint.PostOn('/events').muteExceptions();
}
```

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
- To detect a muted error, check [`exception()`](#exception). `body()` can be `null` after a success too.

::: warning
Setup errors are muted too, such as a Named Credential that does not exist. Other exceptions are still thrown, such as the one for a missing [path value](/callout/params#path).
:::

## exception

The muted exception, or `null` after a success. Use it when the caller goes on, but needs to know why the callout failed.

**Signature**

```apex
Exception exception();
```

**Example**

Sync a list of accounts with a muted endpoint. The facade method returns the whole response:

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

`Sync_Error__c` is empty after a success. After a failure it holds a message such as:

```text
Status code 400: {"message":"Unknown product"}
Read timed out
```

- After an error status code it is a [`Callout.ErrorResponseException`](/callout/response#callout-errorresponseexception). Cast it to read the status code or the typed error.
- When no response came back, it is a `CalloutException`.
