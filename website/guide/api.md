# API

The API is the facade of one external system, such as `SapCallout` or `FakeApiCallout`. It holds the API config that all endpoints of the system share, and its methods are the only way the rest of the code calls the system.

```apex
public interface Api {
    void config(ApiConfig config);
}
```

## Create a Facade

```apex
public with sharing class FakeApiCallout extends Callout implements Callout.Api {
    public void config(Callout.ApiConfig config) {
        config.namedCredential('FakeApi');
    }
}
```

Callout Lib passes the API config to `config()`, and the method fills it in. `Callout.send()` needs only the `Callout.Api` interface. Extending the abstract `Callout` class lets the [facade methods](#facade-methods) call `send()` without the `Callout.` prefix.

## Named Credential

`namedCredential(String name)` of the API config names the Named Credential. Every endpoint of the facade sends its request to:

```text
callout:<name><path of the endpoint>
```

With `config.namedCredential('FakeApi')` and an endpoint on `/posts/{postId}`, the request goes to `callout:FakeApi/posts/1`. See [Installation](/installation#named-credentials) for the Named Credential setup.

## Facade Methods

Give the facade a static `call()` that returns a new instance, and one method per endpoint, like a SOQL Lib selector. The method sends the endpoint and casts the body, so callers get a typed response and never see `Callout.send()`:

```apex
public with sharing class FakeApiCallout extends Callout implements Callout.Api {
    public static FakeApiCallout call() {
        return new FakeApiCallout();
    }

    public void config(Callout.ApiConfig config) {
        config.namedCredential('FakeApi');
    }

    public FakeApiGetPosts.Response getPosts() {
        return (FakeApiGetPosts.Response) send(new FakeApiGetPosts()).body();
    }

    public FakeApiGetPost.Response getPost(Integer postId) {
        return (FakeApiGetPost.Response) send(new FakeApiGetPost(), postId).body();
    }

    public FakeApiCreatePost.Response createPost(FakeApiCreatePost.Request request) {
        return (FakeApiCreatePost.Response) send(new FakeApiCreatePost(), request).body();
    }
}
```

```apex
FakeApiGetPost.Response post = FakeApiCallout.call().getPost(1);
```

`send()` is the static `Callout.send()`, which the facade inherits from `Callout`. Call it without `this.`: `this.send()` does not compile. One instance can send any number of callouts.

The facade then lists every endpoint of the system in one place.

::: tip
Facade methods are a convention. `Callout.send()` is public, so code can also send an endpoint directly, such as `Callout.send(new FakeApiGetPost(), 1)`. Keep every call in the facade so that a search for `FakeApiCallout.` finds every callout to the system.
:::

## API Config

The API config is shared by every endpoint of the facade. Besides the Named Credential, the API config accepts an error response type, a logging setting, `muteExceptions()`, a description, a timeout and headers:

```apex
public void config(Callout.ApiConfig config) {
    config.namedCredential('FakeApi')
        .errorResponseType(FakeApiCallout.Error.class)
        .description('Public test API')
        .timeout(20000)
        .header('Accept', 'application/json');
}
```

| Method                                | What it does                                                                                                                 |
| ------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| `namedCredential(String name)`        | The Named Credential the endpoints send through. Required. Its URL must not end with a query string, see the note below.     |
| `errorResponseType(System.Type type)` | The type the error bodies of every endpoint are deserialized into. See [Error Response Type](#error-response-type).          |
| `logAll()`                            | Logs every callout of the system. See [Logging](#logging).                                                                   |
| `logErrors()`                         | Logs only errors. The default.                                                                                               |
| `logNothing()`                        | Logs no callout of the system.                                                                                               |
| `muteExceptions()`                    | `Callout.send()` returns an empty response instead of throwing, for every endpoint. See [Mute Exceptions](#mute-exceptions). |
| `description(String text)`            | Stored, not used yet.                                                                                                        |
| `timeout(Integer timeout)`            | The timeout of every endpoint, in milliseconds. See [Timeout and Headers](#timeout-and-headers).                             |
| `header(String name, String value)`   | A header on every request of the system. See [Timeout and Headers](#timeout-and-headers).                                    |

### Timeout and Headers

Set the timeout and the headers every endpoint of the system shares once, in the API config:

```apex
public void config(Callout.ApiConfig config) {
    config.namedCredential('FakeApi')
        .timeout(20000)
        .header('Accept', 'application/json');
}
```

- **Timeout:** in milliseconds. An endpoint config with its own [`timeout()`](/guide/endpoint-config#timeout) replaces it for that endpoint.
- **Headers:** the request gets the headers of the API config, then those of the [endpoint config](/guide/endpoint-config#headers), then those of the [request params](/guide/params#headers). A later header replaces an earlier one with the same name; names are compared without regard to case. A header with a `null` value is skipped and replaces nothing.

::: tip Secrets
Keep API keys and tokens out of the code. Put them in the Named Credential, as a custom header that reads them from its External Credential. Salesforce adds that header when it sends the request, so the key is not in the source, and the [logger](/guide/logging) does not see it.

Write the header value as a formula in `{!...}`, such as `{!'Bearer ' & $Credential.FakeApi.apiKey}`, and turn on **Allow Formulas in HTTP Header** on the Named Credential (`allowMergeFieldsInHeader` in its metadata). Without either, Salesforce sends the formula as plain text.

A header named `Authorization` in the API config, the endpoint config or the request params replaces the one the Named Credential adds.
:::

::: warning Named Credential URL
Keep the query string out of the URL of the Named Credential. Salesforce adds the path after the whole URL, so `https://api.example.com?key=abc` and the path `/posts` become `https://api.example.com?key=abc/posts`.
:::

### Formulas and User Input

With **Allow Formulas in HTTP Header** on, Salesforce evaluates `{!...}` in every header of the request, not only in the ones of the Named Credential. With **Allow Formulas in HTTP Body**, it does so in the body. Text that a user typed, such as a comment that contains `{!$Credential.FakeApi.apiKey}`, is then sent with the key in its place.

- Path, query and form values are safe: URL encoding breaks the formula.
- Headers from `Params.header()` and bodies from `body()`, a `String` or an object serialized to JSON, are not. Keep text from users out of them on such a Named Credential.
- Turn on formulas in the body only when the body needs one.

### Error Response Type

A system usually returns its errors in one format. Set it once in the API config, and the body of every status code of `400` and above is deserialized into it:

```apex
public with sharing class FakeApiCallout extends Callout implements Callout.Api {
    public void config(Callout.ApiConfig config) {
        config.namedCredential('FakeApi').errorResponseType(FakeApiCallout.Error.class);
    }

    public class Error {
        public String error;
        public String message;
    }
}
```

An endpoint config replaces it with its own [`errorResponseType()` or `responseTypeForCode()`](/guide/endpoint-config#response-types). The deserialized error comes with `Callout.ErrorResponseException`. See [Error Responses](/guide/send#error-responses).

### Logging

`logAll()`, `logErrors()` and `logNothing()` set which callouts of the system reach the [logger](/guide/logging). By default, only errors do.

```apex
public void config(Callout.ApiConfig config) {
    config.namedCredential('FakeApi').logAll();
}
```

An endpoint config replaces the setting for its endpoint with its own [`logAll()`, `logErrors()` or `logNothing()`](/guide/endpoint-config#logging). See [Configure Logging](/guide/logging#configure-logging).

### Mute Exceptions

```apex
public void config(Callout.ApiConfig config) {
    config.namedCredential('FakeApi').muteExceptions();
}
```

For every endpoint of the system, `Callout.send()` returns an empty response instead of throwing `Callout.ErrorResponseException` or a `CalloutException`. An endpoint config cannot turn it off. See [Mute Exceptions](/guide/send#mute-exceptions).
