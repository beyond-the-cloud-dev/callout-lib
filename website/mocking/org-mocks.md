# Org Mocks

Answer callouts in scratch orgs and sandboxes that are not connected to the external system.

::: tip
Org mocks never answer in Apex tests. For those, see [Unit Tests](/mocking/unit-tests).
:::

## How It Works

The org mock with `asDefault()` answers, and nothing is sent:

| Org         | Default org mock answers                          |
| ----------- | ------------------------------------------------- |
| Scratch org | Yes                                               |
| Sandbox     | Only with [`mockInSandboxes()`](#mockinsandboxes) |
| Production  | Never                                             |

Without a default org mock, the real callout is made.

## Endpoint.OrgMockable

**Signature**

```apex
public interface OrgMockable {
    List<OrgMock> orgMocks();
}
```

**Example**

```apex
public with sharing class FakeApiGetPost implements Endpoint.Definition, Endpoint.Parameterized, Endpoint.OrgMockable {
    // api(), config() and params()

    public List<Endpoint.OrgMock> orgMocks() {
        return new List<Endpoint.OrgMock>{
            Endpoint.OrgMock('Found')
                .body('{"id":1,"title":"Mocked post"}')
                .asDefault(),
            Endpoint.OrgMock('Not found')
                .statusCodeNotFound()
                .body('{"error":"Not Found"}'),
            Endpoint.OrgMock('Timeout')
                .throwsException(new CalloutException('Read timed out'))
        };
    }
}
```

The answer is handled like a real response, so an [error status code](/configuration/status-codes) throws [`Callout.ErrorResponseException`](/callout/response#callout-errorresponseexception).

::: warning
A callout after DML in the same transaction fails with `You have uncommitted work pending`. An org mock does not check this, so code that works in a scratch org can fail against the real system.
:::

**Available Methods**

```apex
// Scenario name. Starts with status 200 and no body
static Endpoint.OrgMock OrgMock(String name);
// Status Code
OrgMock statusCode(Integer statusCode);
OrgMock statusCodeOk();                  // 200
OrgMock statusCodeCreated();             // 201
OrgMock statusCodeNotFound();            // 404
OrgMock statusCodeInternalServerError(); // 500
// Body: a String as it is, anything else as JSON
OrgMock body(Object body);
// Headers
OrgMock header(String name, String value);
// Exception instead of a response
OrgMock throwsException(Exception error);
// Makes this org mock answer
OrgMock asDefault();
```

## Switch Scenarios

To try another scenario, move `asDefault()` to its org mock and deploy:

```apex
Endpoint.OrgMock('Found').body('{"id":1,"title":"Mocked post"}'),
Endpoint.OrgMock('Not found').statusCodeNotFound().asDefault()
```

To call the real system from a scratch org, remove `asDefault()` from every org mock of the endpoint.

## mockInSandboxes

The default org mock of the endpoint answers in every sandbox too.

**Signature**

```apex
Endpoint.Config mockInSandboxes();
```

**Example**

```apex
public Endpoint.Config config() {
    return Endpoint.GetOn('/posts/{postId}').mockInSandboxes();
}
```
