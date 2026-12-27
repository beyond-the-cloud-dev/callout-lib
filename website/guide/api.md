# API

The API is the facade of one external system, such as `SapCallout` or `FakeApiCallout`. It holds the config that every endpoint of the system shares, and the rest of the code calls the system only through its methods.

## Create a Facade

Implement `Callout.Api`, name the Named Credential in `config()` and add one static method per endpoint:

```apex
public with sharing class FakeApiCallout implements Callout.Api {
    public Callout.ApiConfig config() {
        return Callout.NamedCredential('FakeApi');
    }

    public static FakeApiGetPosts.Response getPosts() {
        return (FakeApiGetPosts.Response) Callout.send(new FakeApiGetPosts()).body();
    }

    public static FakeApiGetPost.Response getPost(Integer postId) {
        return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId).body();
    }

    public static FakeApiCreatePost.Response createPost(FakeApiCreatePost.Request request) {
        return (FakeApiCreatePost.Response) Callout.send(new FakeApiCreatePost(), request).body();
    }
}
```

Each method sends its endpoint and casts the body, so callers get a typed response:

```apex
FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
```

The methods are a convention: `Callout.send()` also works without them. Keep every call in the facade, so that a search for `FakeApiCallout.` finds every callout to the system.

::: tip Facade in a core package
A facade method names its endpoint class, so a facade in a core package cannot have methods for endpoints in team packages. Keep only `config()` in the core class, and let each team add the methods to a class in its own package.
:::

## API Config

```apex
public Callout.ApiConfig config() {
    return Callout.NamedCredential('FakeApi')
        .timeout(20000)
        .header('Accept', 'application/json')
        .errorResponseType(FakeApiCallout.Error.class);
}
```

| Method                                    | What it does                                                                                       |
| ----------------------------------------- | -------------------------------------------------------------------------------------------------- |
| `Callout.NamedCredential(String name)`    | Starts the config. Every request goes to `callout:<name><path>`.                                   |
| `timeout(Integer timeout)`                | The timeout of every endpoint, in milliseconds.                                                    |
| `header(String name, String value)`       | Adds a header to every request.                                                                    |
| `errorResponseType(System.Type type)`     | The type that error bodies are deserialized into. See [Error Response Type](#error-response-type). |
| `logAll()`, `logErrors()`, `logNothing()` | Which callouts reach your [logger](/guide/logging). By default, only errors.                       |
| `muteExceptions()`                        | Returns an empty response instead of throwing. See [Mute Exceptions](/guide/send#mute-exceptions). |
| `description(String text)`                | Stored, not used yet.                                                                              |

An [endpoint config](/guide/endpoint-config) can replace the timeout, headers, error response type and logging for its endpoint. It cannot turn `muteExceptions()` off.

## Error Response Type

A system usually returns its errors in one format. Declare it once, in the facade, and pass it to `errorResponseType()`:

```apex
public class Error {
    public String error;
    public String message;
}
```

The body of every status code of `400` and above is deserialized into it. It comes with [`Callout.ErrorResponseException`](/guide/send#error-responses).

## Secrets

Keep API keys and tokens out of the code. Add them to the Named Credential as a custom header with a formula, such as `{!'Bearer ' & $Credential.FakeApi.apiKey}`, and turn on **Allow Formulas in HTTP Header**. Salesforce fills in the value when it sends the request, so neither the source nor your [logger](/guide/logging) contains it.

::: warning User input
With **Allow Formulas in HTTP Header** on, Salesforce evaluates `{!...}` in every header of the request. With **Allow Formulas in HTTP Body**, it does so in the body too. A user who types `{!$Credential.FakeApi.apiKey}` could then send your key, so keep text from users out of the parts that allow formulas. Path, query and form values are safe, because they are URL-encoded.
:::
