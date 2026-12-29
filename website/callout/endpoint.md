# Endpoint

An endpoint is one HTTP method and path of an external system, such as `GET /posts`, in its own class.

**Example**

```apex
public with sharing class FakeApiGetPosts implements Endpoint.Definition {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.GetOn('/posts')
            .timeout(20000)
            .successResponseType(FakeApiGetPosts.Response.class);
    }

    public class Response {
        public List<Post> data;
    }

    public class Post {
        public Integer id;
        public String title;
    }
}
```

## Endpoint.Definition

`api()` returns the [facade](/callout/api) the endpoint belongs to, and `config()` the settings of the endpoint.

**Signature**

```apex
public interface Definition {
    Callout.Api api();
    Config config();
}
```

**Available Methods**

```apex
// Headers
Config header(String name, String value);
// Timeout
Config timeout(Integer timeout);
// Status Codes
Config successCode(Integer statusCode);
Config successCodes(Set<Integer> statusCodes);
Config errorCode(Integer statusCode);
Config errorCodes(Set<Integer> statusCodes);
// Response Types
Config successResponseType(System.Type type);
Config errorResponseType(System.Type type);
Config responseTypeForCode(Integer statusCode, System.Type type);
// Compression
Config compressed();
// Client Certificate
Config clientCertificateName(String certificateName);
// Logger
Config logAll();
Config logErrors();
Config logNothing();
// Mute Exceptions
Config muteExceptions();
// Org Mocks
Config mockInSandboxes();
// Stored, not used yet
Config description(String description);
Config requestType(System.Type type);
```

`config()` starts with the [method and path](/configuration/method-and-path). Every other setting is optional. The endpoint and its facade name each other, so deploy them together.

## Endpoint.Parameterized

Optional. Puts the caller's input into the path, query, headers and body. See [Request Params](/callout/params).

**Signature**

```apex
public interface Parameterized {
    Params params(Object input);
}
```

**Example**

```apex
public with sharing class FakeApiGetPost implements Endpoint.Definition, Endpoint.Parameterized {
    // api() and config()

    public Endpoint.Params params(Object postId) {
        return Endpoint.Params().path('postId', postId);
    }
}
```

## Endpoint.OrgMockable

Optional. Answers callouts in scratch orgs and sandboxes. See [Org Mocks](/mocking/org-mocks).

**Signature**

```apex
public interface OrgMockable {
    List<OrgMock> orgMocks();
}
```

**Example**

```apex
public with sharing class FakeApiGetPosts implements Endpoint.Definition, Endpoint.OrgMockable {
    // api() and config()

    public List<Endpoint.OrgMock> orgMocks() {
        return new List<Endpoint.OrgMock>{
            Endpoint.OrgMock('Found')
                .body('{"data":[{"id":1,"title":"Mocked post"}]}')
                .asDefault()
        };
    }
}
```
