# Org Mocks

Answer callouts in scratch orgs, which are usually not connected to external systems.

::: tip
Org mocks are for people who click through the app. They never answer in Apex tests. For those, see [Unit Tests](/mocking/unit-tests).
:::

## How It Works

1. **Declare org mocks** on the endpoint, one per scenario
2. **Mark one** with `asDefault()`
3. **Use the app** in a scratch org - the default org mock answers, and nothing is sent

In sandboxes and production, and when an endpoint has no default org mock, the real callout is made.

## Callout.OrgMockable

Implement it on the [endpoint](/callout/endpoint).

**Signature**

```apex
public interface OrgMockable {
    List<OrgMock> orgMocks();
}
```

**Example**

```apex
public with sharing class FakeApiGetPost implements Callout.Endpoint, Callout.Parameterized, Callout.OrgMockable {
    // api(), config() and params()

    public List<Callout.OrgMock> orgMocks() {
        return new List<Callout.OrgMock>{
            Callout.OrgMock()
                .name('Found')
                .body('{"id":1,"title":"Mocked post"}')
                .asDefault(),
            Callout.OrgMock()
                .name('Not found')
                .statusCodeNotFound()
                .body('{"error":"Not Found"}'),
            Callout.OrgMock()
                .name('Timeout')
                .throwsException(new CalloutException('Read timed out'))
        };
    }
}
```

The answer is handled like a real response: the body must fit the [response type](/configuration/response-types), and a status code of `400` or above throws [`Callout.ErrorResponseException`](/callout/response#callout-errorresponseexception).

::: warning
Salesforce allows no callout after DML, but an org mock does not check this. See [DML Before a Callout](/architecture/transactions#dml-before-a-callout).
:::

**Available Methods**

```apex
static Callout.OrgMock OrgMock(); // Status 200 and no body

// Scenario name, for people who read the code
OrgMock name(String name);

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
Callout.OrgMock().name('Found').body('{"id":1,"title":"Mocked post"}'),
Callout.OrgMock().name('Not found').statusCodeNotFound().asDefault()
```

To call the real system from a scratch org, remove `asDefault()` from every org mock of the endpoint.
