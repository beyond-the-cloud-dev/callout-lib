# Callout Lib: Testing

`Callout.mock(BillingGetInvoice.class)` answers the callouts of one endpoint. `HttpMock.requestsTo(...)` shows what was sent.

## Rules

1. Mock every endpoint that the code calls, by its class. The mock works at once, so no other call has to follow. Don't write classes that implement `HttpCalloutMock`, and don't call `Test.setMock()`.
2. Test the facade in `<System>CalloutTest`. Each method gets one test for a success, and one for each status code that the method handles.
3. In the success test, check the returned value and the request that was sent.
4. Test the code that calls the facade in the same way, with `Callout.mock(...)`. The facade needs no stub and no interface.
5. Insert records before `Test.startTest()`, and run the callouts after it.
6. With the `btcdev` package write `btcdev.Callout.mock(...)` and `btcdev.HttpMock`. A copy of `HttpMock` in your project doesn't answer the callouts of the package. Give the mock a JSON text: an object works only when its class has `@JsonAccess(serializable='always')`.

## Example

These tests are for the facade in [SKILL.md](../SKILL.md):

```apex
@IsTest
private class BillingCalloutTest {
    @IsTest
    static void getsInvoice() {
        Callout.mock(BillingGetInvoice.class).body('{"invoiceNumber":"INV/42","dueDate":"2027-01-31","lines":[{"product":"Support","amount":120.5}]}');

        Test.startTest();
        BillingGetInvoice.Response invoice = BillingCallout.getInvoice('INV/42');
        Test.stopTest();

        Assert.areEqual(Date.newInstance(2027, 1, 31), invoice.dueDate, 'The due date should come from the response.');
        Assert.areEqual(120.5, invoice.lines[0].amount, 'The lines should come from the response.');
        Assert.areEqual(1, HttpMock.requestsTo('callout:Billing/invoices/INV%2F42').get(), 'The number should be in the path.');
    }

    @IsTest
    static void returnsNullForUnknownInvoice() {
        Callout.mock(BillingGetInvoice.class).statusCodeNotFound().body('{"code":"UNKNOWN","message":"No such invoice"}');

        Test.startTest();
        BillingGetInvoice.Response invoice = BillingCallout.getInvoice('INV-1');
        Test.stopTest();

        Assert.isNull(invoice, 'An unknown invoice should be null.');
    }

    @IsTest
    static void throwsWhenBillingFails() {
        Callout.mock(BillingGetInvoice.class).statusCodeInternalServerError().body('{"code":"DOWN","message":"Try later"}');

        Callout.ErrorResponseException thrown;
        Test.startTest();
        try {
            BillingCallout.getInvoice('INV-1');
        } catch (Callout.ErrorResponseException e) {
            thrown = e;
        }
        Test.stopTest();

        BillingCallout.Error error = (BillingCallout.Error) thrown?.error();
        Assert.areEqual(500, thrown?.statusCode(), 'The failure should reach the caller.');
        Assert.areEqual('Try later', error?.message, 'The error body should have its type.');
    }

    @IsTest
    static void createsInvoice() {
        Callout.mock(BillingCreateInvoice.class).statusCodeCreated().body('{"invoiceNumber":"INV-7"}');
        BillingCreateInvoice.Request request = new BillingCreateInvoice.Request();
        request.requestId = 'a1';
        request.customer = 'Acme';
        request.amount = 120.5;

        Test.startTest();
        BillingCreateInvoice.Response invoice = BillingCallout.createInvoice(request);
        Test.stopTest();

        HttpRequest sent = HttpMock.requestsTo('callout:Billing/invoices').lastPost();
        Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(sent.getBody());
        Assert.areEqual('INV-7', invoice.invoiceNumber, 'The number should come from the response.');
        Assert.areEqual('a1', sent.getHeader('X-Request-Id'), 'The request id should be sent as a header.');
        Assert.areEqual(new Map<String, Object>{ 'customer' => 'Acme', 'amount' => 120.5 }, body, 'Only the invoice should be in the body.');
    }
}
```

## What the mock answers

| You need | Call after `Callout.mock(...)` |
|---|---|
| Body | `.body('{"id":1}')`, `.body(object)` (turned into JSON), `.body(blob)` or `.staticResource('Name')` |
| Status code | `.statusCodeCreated()`, `.statusCodeNoContent()`, `.statusCodeBadRequest()`, `.statusCodeNotFound()`, `.statusCodeInternalServerError()` and others, or `.statusCode(409)` |
| Header | `.header('Location', '/invoices/7')` |
| No answer | `.throwsException(new CalloutException('Read timed out'))` |

Without any of these the mock answers with status code 200 and the body `{}`. `Callout.mock(...)` returns a `Callout.Mock`, which only describes the response: it has no `whenGetOn()` and no `mock()`.

**Several answers.** Mock the endpoint once per answer. Each callout gets the next one, and the last one repeats:

```apex
Callout.mock(BillingGetInvoice.class).statusCodeServiceUnavailable();
Callout.mock(BillingGetInvoice.class).body('{"invoiceNumber":"INV-1"}');
```

**Answers that depend on the path.** A mock answers every request with its HTTP method and with its Named Credential and path, up to the first placeholder, in the URL. Here that is `GET` and `callout:Billing/invoices/`. So all invoices share one list of answers, and an endpoint such as `GET /invoices/{invoiceNumber}/lines` shares it too. When the order of the callouts is not enough, name the complete URLs with `HttpMock`. The longest one that matches wins, also over `Callout.mock(...)`, and this chain ends with `.mock()`:

```apex
new HttpMock()
    .whenGetOn('callout:Billing/invoices/INV-1').body('{"invoiceNumber":"INV-1"}')
    .whenGetOn('callout:Billing/invoices/INV-2').statusCodeInternalServerError()
    .mock();
```

## What was sent

`HttpMock.requestsTo(url)` needs the exact URL of the request: `callout:<Named Credential>`, the path and the query string, such as `callout:Billing/invoices?status=OPEN&customer=Acme+Ltd`.

- Query parameters are in the order of the `query(...)` calls, and `null` values are left out.
- A space is `%20` in the path and `+` in the query string.

| Call | Result |
|---|---|
| `.get()`, `.post()`, `.put()`, `.patch()`, `.deletex()`, `.all()` | Number of requests |
| `.lastGet()`, `.lastPost()`, `.last()` and so on | The last `HttpRequest`, or `null` |
| `.captured()`, `.capturedPosts()` and so on | All requests, in the order they were sent |

## Logger and org mocks

- Mocked callouts reach the logger like real ones, also in the deployment that adds it. To test it, mock a failure and check what it saved.
- Platform events that the logger publishes reach their trigger at `Test.stopTest()`.
- Org mocks never answer in tests, so nothing covers `orgMocks()`. Call it once, or the endpoint class can miss the 75% coverage that a deployment with specified tests needs: `Assert.areEqual(3, new BillingGetInvoice().orgMocks().size(), 'Each scenario should have an org mock.');`.

## Common mistakes

| Symptom | Cause | Fix |
|---|---|---|
| `requestsTo(...)` counts 0, or `lastGet()` is `null` | The URL is not exact | Add `callout:<Named Credential>`, the encoding and the query string |
| `HTTP Endpoint ... hasn't been mocked.` or `HTTP Method ... hasn't been mocked.` | The code calls an endpoint without a mock | Add `Callout.mock(...)` for that endpoint |
| `Methods defined as TestMethod do not support Web service callouts` | No mock at all, or with the package a mock from `Test.setMock()` or your own `HttpMock` | Use `Callout.mock(...)`, with the package `btcdev.Callout.mock(...)` |
| An endpoint gets the answer of another one | Both belong to one system and share the HTTP method and the start of the path | Mock them in the order of the callouts, or name the complete URLs with `HttpMock` |
| `You have uncommitted work pending` | The test inserts a record right before the callout | Insert before `Test.startTest()` |
