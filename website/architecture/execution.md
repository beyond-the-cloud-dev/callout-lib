# Execution

What happens when a facade method calls `Callout.send()`.

## Steps

1. **Settings** - `config()` of the [API](/callout/api) and of the [endpoint](/callout/endpoint) return their settings, and `params()` maps the input to the [request params](/callout/params)
2. **Request** - The three are merged into one request to `callout:<Named Credential><path>?<query>`
3. **Callout** - The request is sent. In a scratch org, and in a sandbox with [`mockInSandboxes()`](/mocking/org-mocks#mockinsandboxes), the default [org mock](/mocking/org-mocks) answers instead
4. **Logger** - Your [logger](/advanced/logger) receives the result, by default only after a failure
5. **Response** - A [success status code](/configuration/status-codes), by default `200` to `299`, returns a [`Callout.Response`](/callout/response). Any other status code throws a [`Callout.ErrorResponseException`](/callout/response#callout-errorresponseexception), unless it is [muted](/advanced/mute-exceptions)

## Which Setting Wins

The more specific setting wins. For each setting, the first one that is set is used:

| Setting                                                                    | Order                                            |
| -------------------------------------------------------------------------- | ------------------------------------------------ |
| [Headers](/configuration/headers), by name                                 | Request params, endpoint, API                    |
| [Query parameters](/configuration/query-parameters), by name               | Request params, API                              |
| [Timeout](/configuration/timeout)                                          | Endpoint, API, Salesforce default                |
| [Client certificate](/configuration/client-certificate)                    | Endpoint, API                                    |
| [Status codes](/configuration/status-codes), by code                       | Endpoint, API, default                           |
| [Type per status code](/configuration/response-types#responsetypeforcode)  | Endpoint, API                                    |
| [Success response type](/configuration/response-types#successresponsetype) | `responseTypeForCode()`, `successResponseType()` |
| [Error response type](/configuration/response-types#errorresponsetype)     | `responseTypeForCode()`, endpoint, API           |
| [Logging](/advanced/logger#what-is-logged)                                 | Endpoint, API, `logErrors()`                     |

[`muteExceptions()`](/advanced/mute-exceptions) is different: it is on when the endpoint or the API turns it on.
