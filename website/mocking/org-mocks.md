# Org Mocks

Answer callouts in scratch orgs, and in sandboxes if you turn it on. These orgs are often not connected to external systems.

::: tip
Org mocks are for people who click through the app. They never answer in Apex tests. For those, see [Unit Tests](/mocking/unit-tests).
:::

## How It Works

1. **Declare org mocks** on the endpoint, one per scenario
2. **Mark one** with `asDefault()`
3. **Use the app** in a scratch org - the default org mock answers, and nothing is sent

Sandboxes make the real callout, unless the endpoint turns on [`mockInSandboxes()`](#mockinsandboxes). In production, and when an endpoint has no default org mock, the real callout is always made.

## Endpoint.OrgMockable

Implement it on the [endpoint](/callout/endpoint).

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

The answer is handled like a real response: the body must fit the [response type](/configuration/response-types), and an [error status code](/configuration/status-codes) throws [`Callout.ErrorResponseException`](/callout/response#callout-errorresponseexception).

::: warning
Salesforce allows no callout after DML, but an org mock does not check this. See [DML Before a Callout](/architecture/transactions#dml-before-a-callout).
:::

**Available Methods**

```apex
// Scenario name, for people who read the code. Starts with status 200 and no body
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

The default org mock of the endpoint answers in sandboxes too. Use it when your sandboxes cannot reach the external system, because it applies to every sandbox.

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
