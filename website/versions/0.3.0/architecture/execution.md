# Execution

What happens when a facade method calls `Callout.send()`.

## Steps

1. **Settings** - `config()` of the [API](/0.3.0/callout/api) and of the [endpoint](/0.3.0/callout/endpoint) return their settings, and `params()` maps the input to the [request params](/0.3.0/callout/params)
2. **Request** - The three are merged into one request to `callout:<Named Credential><path>?<query>`
3. **Callout** - The request is sent. In a scratch org, the default [org mock](/0.3.0/mocking/org-mocks) answers instead
4. **Logger** - Your [logger](/0.3.0/advanced/logger) receives the result, by default only after a failure
5. **Response** - A status code below `400` returns a [`Callout.Response`](/0.3.0/callout/response). Any other status code throws a [`Callout.ErrorResponseException`](/0.3.0/callout/response#callout-errorresponseexception), unless it is [muted](/0.3.0/advanced/mute-exceptions)

## Which Setting Wins

The more specific setting wins. For each setting, the first one that is set is used:

| Setting                                                                    | Order                                            |
| -------------------------------------------------------------------------- | ------------------------------------------------ |
| [Headers](/0.3.0/configuration/headers), by name                                 | Request params, endpoint, API                    |
| [Query parameters](/0.3.0/configuration/query-parameters), by name               | Request params, API                              |
| [Timeout](/0.3.0/configuration/timeout)                                          | Endpoint, API, Salesforce default                |
| [Client certificate](/0.3.0/configuration/client-certificate)                    | Endpoint, API                                    |
| [Type per status code](/0.3.0/configuration/response-types#responsetypeforcode)  | Endpoint, API                                    |
| [Success response type](/0.3.0/configuration/response-types#successresponsetype) | `responseTypeForCode()`, `successResponseType()` |
| [Error response type](/0.3.0/configuration/response-types#errorresponsetype)     | `responseTypeForCode()`, endpoint, API           |
| [Logging](/0.3.0/advanced/logger#what-is-logged)                                 | Endpoint, API, `logErrors()`                     |

[`muteExceptions()`](/0.3.0/advanced/mute-exceptions) is different: it is on when the endpoint or the API turns it on.
