# Org Mocks

Scratch orgs are usually not connected to external systems. An endpoint can declare org mocks, and the default one answers in scratch orgs instead of the real system.

::: tip Org mocks are not test mocks
Org mocks are for people clicking through the app. They never answer in Apex tests. To mock a callout in a test, see [Unit Tests](/guide/unit-tests).
:::

## Declare Org Mocks

Implement `Callout.OrgMockable` on the [endpoint](/guide/endpoint) and return one org mock per scenario:

```apex
public with sharing class FakeApiGetPost implements Callout.Endpoint, Callout.Parameterized, Callout.OrgMockable {
    // config(), api() and params()

    public List<Callout.OrgMock> orgMocks() {
        return new List<Callout.OrgMock>{
            Callout.OrgMock().name('Found').statusCodeOk().body('{"id":1,"title":"Mocked post"}').asDefault(),
            Callout.OrgMock().name('Not found').statusCodeNotFound().body('{"error":"Not Found"}'),
            Callout.OrgMock().name('Timeout').throwsException(new CalloutException('Read timed out'))
        };
    }
}
```

- `body()` takes a `String`, sent as it is, or any other value, serialized to JSON.
- `throwsException()` fails the way a real callout does when no response comes back.
- `asDefault()` marks the org mock that answers.

The [API Reference](/api/reference#callout-orgmock) lists every method.

## When an Org Mock Answers

The default org mock answers in a scratch org, outside Apex tests. In every other case the real callout is made, also when an endpoint has no default org mock.

The answer is handled like a real response. The body must fit the response type of its status code, and a status code of `400` or above throws [`Callout.ErrorResponseException`](/guide/send#error-responses).

::: warning DML before the callout
Salesforce allows no callout after uncommitted DML, but an org mock does not check this. Code that works in a scratch org can fail against the real system with `You have uncommitted work pending`. Test the order of DML and callouts in a sandbox.
:::

## Switch Scenarios

To try another scenario, move `asDefault()` to its org mock and deploy:

```apex
Callout.OrgMock().name('Found').statusCodeOk().body('{"id":1,"title":"Mocked post"}'),
Callout.OrgMock().name('Not found').statusCodeNotFound().body('{"error":"Not Found"}').asDefault(),
```

To call the real system from a scratch org, remove `asDefault()` from every org mock of the endpoint.
