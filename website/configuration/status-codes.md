# Status Codes

Choose which status codes are a success and which are an error.

**Example**

```apex
public Endpoint.Config config() {
    return Endpoint.GetOn('/users/{userId}')
        .successResponseType(FakeApiGetUser.Response.class)
        .successCode(404);
}
```

By default, the status codes from `200` to `299` are a success. All others are an error, also a redirect such as `302`.

|                                                       | Success                      | Error                                     |
| ----------------------------------------------------- | ---------------------------- | ----------------------------------------- |
| [`Callout.send()`](/callout/response)                 | Returns a `Callout.Response` | Throws a `Callout.ErrorResponseException` |
| [Logger](/advanced/logger#what-is-logged), by default | Not called                   | Called                                    |

- The status codes of the API apply to all its endpoints. An endpoint can add more, and it wins when both name the same code.
- When one `config()` names a status code twice, the last call wins.
- The [type of the body](/configuration/response-types) doesn't change: a `404` keeps the error response type, and a `206` the success response type. To change it, add [`responseTypeForCode()`](/configuration/response-types#responsetypeforcode).

## successCode

Make a status code a success. Use it for a normal answer, such as a `404` when nothing was found.

**Signature**

```apex
// All endpoints
Callout.ApiConfig successCode(Integer statusCode);
Callout.ApiConfig successCodes(Set<Integer> statusCodes);

// One endpoint
Endpoint.Config successCode(Integer statusCode);
Endpoint.Config successCodes(Set<Integer> statusCodes);
```

**Example**

```apex
// FakeApiCallout
public static FakeApiGetUser.Response getUser(Integer userId) {
    Callout.Response response = Callout.send(new FakeApiGetUser(), userId);

    if (response.httpResponse().getStatusCode() == 404) {
        return null;
    }

    return (FakeApiGetUser.Response) response.body();
}
```

Check the status code before you cast `body()`, because a `404` has the error response type.

## errorCode

Make a status code an error. Use it when the system reports a failure with a status code from `200` to `299`.

**Signature**

```apex
// All endpoints
Callout.ApiConfig errorCode(Integer statusCode);
Callout.ApiConfig errorCodes(Set<Integer> statusCodes);

// One endpoint
Endpoint.Config errorCode(Integer statusCode);
Endpoint.Config errorCodes(Set<Integer> statusCodes);
```

**Example**

```apex
// A 206 means that the export is not complete
Endpoint.GetOn('/posts/export')
    .successResponseType(FakeApiExportPosts.Response.class)
    .errorCode(206)
    .responseTypeForCode(206, FakeApiExportPosts.Error.class);
```
