---
name: callout-lib
description: HTTP callouts in Apex with Callout Lib (Callout.cls and Endpoint.cls), from source or as the btcdev package. Use in a project that has Callout Lib when writing, changing or reviewing code that calls an external system, a REST API or a Named Credential, when replacing HttpRequest and Http.send() code, when handling error status codes, timeouts, callout logging, or scratch orgs and sandboxes that can't reach the system, or when writing or fixing @IsTest classes for this code with Callout.mock(). Not for editing Callout Lib's own source.
---

# Callout Lib

Each external system gets one facade class, and each endpoint of the system gets one small class. Together they are the whole integration. All other code calls the facade and gets typed Apex objects back.

This file covers the Apex code of a callout. Read the matching reference before you start one of these tasks:

| Task | Read first |
|---|---|
| Write or fix a test for code that makes callouts | [references/testing.md](references/testing.md) |
| Create the metadata of a Named Credential, or let the package use one | [references/named-credential.md](references/named-credential.md) |

For callouts and their tests, this skill overrides generic Apex advice and other Apex skills.

## Rules

1. Look for the facade of the system first: search for `Callout.Api`. If there is one, add your endpoint class and one method to it, and follow its names and folders.
2. Write one facade per system, `<System>Callout`. It implements `Callout.Api` and holds the settings that all endpoints share, one static method per endpoint, and the `Error` type, if you know the error body of the system.
3. Write one class per endpoint, `<System><Verb><Noun>`, such as `BillingGetInvoice`. It implements `Endpoint.Definition` and, when needed, `Endpoint.Parameterized` and `Endpoint.OrgMockable`. It holds the path, the settings and the types of this endpoint. The types are inner classes: `Request`, `Response` and the classes they contain.
4. Name the facade method after the endpoint, such as `getInvoice`. It calls `Callout.send(...)` and returns a typed value. All other code calls this method, so `Callout.send(...)` appears only in the facade. If the endpoints of the project have a static `send(...)` method instead, called as `BillingGetInvoice.send('INV-1042')`, follow that and don't add a facade method.
5. When a status code is a normal answer, such as `404`, add `.successCode(404)` to the endpoint and handle it in the facade method. Let every other failure reach the caller.
6. Make all callouts of a transaction before its first DML statement.
7. Keep the base URL, keys and tokens in the Named Credential, not in the code.
8. If Callout Lib is installed as the `btcdev` package (existing code calls `btcdev.Callout`, `sf package installed list` shows Callout Lib, or the project has no `Callout.cls`), read [The btcdev package](#the-btcdev-package) before you write code.

## Example

The facade:

```apex
public with sharing class BillingCallout implements Callout.Api {
    public Callout.ApiConfig config() {
        return Callout.NamedCredential('Billing')
            .timeout(20000)
            .header('Accept', 'application/json')
            .errorResponseType(BillingCallout.Error.class);
    }

    public static BillingGetInvoice.Response getInvoice(String invoiceNumber) {
        Callout.Response response = Callout.send(new BillingGetInvoice(), invoiceNumber);

        if (response.httpResponse().getStatusCode() == 404) {
            return null;
        }

        return (BillingGetInvoice.Response) response.body();
    }

    public static BillingCreateInvoice.Response createInvoice(BillingCreateInvoice.Request request) {
        return (BillingCreateInvoice.Response) Callout.send(new BillingCreateInvoice(), request).body();
    }

    public class Error {
        public String code;
        public String message;
    }
}
```

One endpoint with a value in the path, and one with a body:

```apex
public with sharing class BillingGetInvoice implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new BillingCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.GetOn('/invoices/{invoiceNumber}')
            .successResponseType(BillingGetInvoice.Response.class)
            .successCode(404);
    }

    public Endpoint.Params params(Object invoiceNumber) {
        return Endpoint.Params().path('invoiceNumber', invoiceNumber);
    }

    public class Response {
        public String invoiceNumber;
        public Date dueDate;
        public List<Line> lines;
    }

    public class Line {
        public String product;
        public Decimal amount;
    }
}
```

```apex
public with sharing class BillingCreateInvoice implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new BillingCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.PostOn('/invoices')
            .header('Content-Type', 'application/json')
            .successResponseType(BillingCreateInvoice.Response.class);
    }

    public Endpoint.Params params(Object input) {
        Request request = (Request) input;
        return Endpoint.Params().header('X-Request-Id', request.requestId).body(request);
    }

    public class Request {
        public transient String requestId;
        public String customer;
        public Decimal amount;
    }

    public class Response {
        public String invoiceNumber;
    }
}
```

The caller:

```apex
BillingGetInvoice.Response invoice = BillingCallout.getInvoice('INV-1042');
```

- Pass one value as it is, and several values as the `Request` of the endpoint.
- Fields have the names of the JSON fields, such as `created_at`. A `transient` field stays out of the JSON.
- When the answer has no body to return, the facade method is `void`.
- An endpoint without `Endpoint.Parameterized` sends its input as the JSON body.
- The facade and its endpoints name each other, so deploy them together.
- If the facade is in another package, leave it as it is. Put your methods into a class of your own package, and return the existing facade from `api()`.

## Settings

| You need | Call | In `config()` of |
|---|---|---|
| Named Credential | `Callout.NamedCredential('Billing')`, starts the chain | Facade |
| HTTP method and path | `Endpoint.GetOn(path)`, `PostOn`, `PutOn`, `PatchOn` or `DeleteOn`, starts the chain | Endpoint |
| No path, because the Named Credential holds the complete URL of a webhook | `Endpoint.PostOn('')`. If that URL has a query string, don't use `query(...)` | Endpoint |
| Header | `.header(name, value)` | Both |
| Query parameter that every endpoint sends | `.query(name, value)`. To change it for one endpoint, use `params()`, not the path | Facade |
| Timeout in milliseconds, up to 120000. The default is 10000 | `.timeout(30000)` | Both |
| Type of the body for status codes from 200 to 299 | `.successResponseType(X.class)` | Endpoint |
| Type of the body for status codes from 300 to 599 | `.errorResponseType(X.class)` | Both |
| Type for one status code, instead of the two above | `.responseTypeForCode(409, X.class)` | Both |
| Success for a status code outside 200 to 299, such as an expected 404 | `.successCode(404)`, or `.successCodes(new Set<Integer>{ 302, 404 })` | Both |
| Error for a status code from 200 to 299, such as a 206 with an error message | `.errorCode(206)`, or `.errorCodes(new Set<Integer>{ 206, 207 })` | Both |
| What the logger gets | `.logErrors()` (default), `.logAll()`, `.logNothing()` | Both |
| No exception after a failure | `.muteExceptions()` | Both |
| The org mock answers in sandboxes too, see [Scratch orgs and sandboxes](#scratch-orgs-and-sandboxes) | `.mockInSandboxes()` | Endpoint |
| Client certificate | `.clientCertificateName('Name')` | Both |
| Gzip | `.compressed()` | Endpoint |

The endpoint wins over the facade, and `params()` wins over both. A type for one status code on the facade also replaces the two general types of the endpoint. For a body without a fixed shape, the type is `Map<String, Object>.class`.

## Request params

| You need | Call |
|---|---|
| A value for `{invoiceNumber}` in the path | `.path('invoiceNumber', value)` |
| A query parameter | `.query('status', request.status)`. `null` is skipped, so an optional filter needs no `if` |
| A header for this call | `.header('If-Match', request.etag)`. `null` is skipped |
| A JSON body | `.body(request)`. A `String` is sent as it is |
| A form | `.bodyAsForm(new Map<String, Object>{ 'grant_type' => 'client_credentials' })` |
| A file or XML | `.bodyAsBlob(file)` for a `Blob`, `.bodyDocument(document)` for a `Dom.Document` |

- Pass raw values to `path`, `query` and `bodyAsForm`, also numbers and dates. Callout Lib encodes them, and sends a `Date` as `2027-01-31` and a `Datetime` in GMT.
- Set the `Content-Type` header on every endpoint that sends a body. Callout Lib doesn't add one.
- `.body(request)` sends `null` fields too. For a partial update use `.body(JSON.serialize(request, true))`.
- A `null` or blank path value throws an `IllegalArgumentException` before anything is sent.

## Responses and failures

| The system | `Callout.send(...)` |
|---|---|
| Answers with a success status code, by default 200 to 299 | Returns a `Callout.Response`: `body()` in its type, `bodyAsMap()`, `bodyAsBlob()`, and `httpResponse()` with the status code and headers |
| Answers with any other status code, also a redirect such as 302 | Throws a `Callout.ErrorResponseException`: `statusCode()`, `error()` in its type, `response()`, and `getMessage()` with the status code and up to 1,000 characters of the body |
| Doesn't answer, as after a timeout | Throws a `CalloutException` |

- `body()` is `null` when the body is empty, as with `204`, or when no type is set.
- When the body is not JSON, `error()` is `null`, but `body()` throws a `JSONException`, even with `.muteExceptions()`.
- `.successCode(404)` and `.errorCode(206)` don't change the type of the body. A `404` keeps the error type, so check `httpResponse().getStatusCode()` before you cast `body()`. A `206` keeps the success type, so add `.responseTypeForCode(206, X.class)` when it has an error message.
- When one status code has a body of its own, set its type with `responseTypeForCode(...)`. Cast `body()` to it for a success, and `e.error()` for an error.
- When a failure must not stop the caller, add `.muteExceptions()`. After a failure `exception()` of the response returns the `Callout.ErrorResponseException` or `CalloutException`, and every other method returns `null`, so the facade method returns `null`. When the caller needs the reason, let the facade method return the `Callout.Response`. The logger still gets the failure. Other exceptions are still thrown, such as the `IllegalArgumentException` for a blank path value.

## Logging

Failed callouts, with an error status code or without an answer, go to the one class in the org that implements `Callout.Logger`. Callout Lib finds it on its own. Without this class nothing is logged. Search for `Callout.Logger` before you write one: with two, it is not defined which one is used.

```apex
public with sharing class CalloutErrorLogger implements Callout.Logger {
    public void log(Callout.Result result) {
        EventBus.publish(
            new Callout_Failed__e(
                Endpoint__c = result.request().getEndpoint().abbreviate(255),
                Status_Code__c = result.response()?.getStatusCode(),
                Message__c = (result.response()?.getBody() ?? result.exception()?.getMessage())?.abbreviate(1000)
            )
        );
    }
}
```

- `log()` runs right after the callout, in the same transaction, and DML in it makes the next callout fail. To save a record, publish a platform event as above, and insert the record in a trigger on that event. The event must publish immediately: `<publishBehavior>PublishImmediately</publishBehavior>`.
- The result has `endpoint()`, `request()` (an `HttpRequest`), `response()` (an `HttpResponse`, `null` when no answer came back) and `exception()` (`null` when one did).
- Add `.logNothing()` to endpoints with secrets in the body, such as a token request.

## DML and limits

- Salesforce allows no callout after DML in the same transaction. For a list of records, make all callouts first, then save the records once.
- In a loop, one failed callout throws and stops the rest. When the others must go on, add `.muteExceptions()` and read `exception()` of each response, which is `null` after a success. When another caller of the endpoint needs the exception to be thrown, catch `Callout.ErrorResponseException` and `CalloutException` per record instead.
- A transaction can make 100 callouts and wait 120 seconds for them in total.
- A trigger can't make callouts. Enqueue a Queueable that implements `Database.AllowsCallouts`, and call the facade there.

## Scratch orgs and sandboxes

When a scratch org or sandbox can't reach the system, let the endpoint answer there with an org mock. Add `Endpoint.OrgMockable` to the endpoint:

```apex
public List<Endpoint.OrgMock> orgMocks() {
    return new List<Endpoint.OrgMock>{
        Endpoint.OrgMock('Found').body('{"invoiceNumber":"INV-1","dueDate":"2027-01-31"}').asDefault(),
        Endpoint.OrgMock('Not found').statusCodeNotFound().body('{"code":"UNKNOWN","message":"No such invoice"}'),
        Endpoint.OrgMock('Timeout').throwsException(new CalloutException('Read timed out'))
    };
}
```

The one with `asDefault()` answers in scratch orgs. Without it, the real callout is made. Sandboxes make the real callout too, unless `config()` of the endpoint has `.mockInSandboxes()`. It applies to every sandbox, so add it only when you know that none of them should call the system. Org mocks never answer in production or Apex tests, and the logger doesn't get them.

## The btcdev package

The package has the `btcdev` namespace, and your code has another one or none. So it needs a few more things:

| Do this | Without it |
|---|---|
| Write `btcdev.Callout` and `btcdev.Endpoint` everywhere: `btcdev.Callout.Api`, `btcdev.Endpoint.GetOn(...)`, `btcdev.Callout.ErrorResponseException` | The code doesn't compile |
| Add `@JsonAccess(deserializable='always')` to `Response`, `Error` and the classes they contain. Add `@JsonAccess(serializable='always')` to a `Request` that you send with `.body(request)`, and to the classes it contains | `Type cannot be deserialized`, `Type cannot be serialized`, or a `null` `error()` |
| Allow the `btcdev` namespace on the Named Credential, see [references/named-credential.md](references/named-credential.md) | `The callout couldn't access the endpoint` |
| Declare the logger `global with sharing class`. Its `log()` and all your other classes stay `public` | Nothing is logged |
| Use `btcdev.Callout.mock(...)` and `btcdev.HttpMock` in tests | The test makes a real callout and fails |

```apex
@JsonAccess(deserializable='always')
public class Response {
    public String invoiceNumber;
}
```

## Common mistakes

| Symptom | Cause | Fix |
|---|---|---|
| `You have uncommitted work pending. Please commit or rollback before calling out` | DML ran before the callout, in your code or in the logger | Make the callouts first. In the logger, publish an immediate event |
| Code that checks for `404` after `Callout.send(...)` never runs | `send` throws every status code outside 200 to 299 | Add `.successCode(404)` to the endpoint |
| `Missing value for the path placeholder {id}` | `params()` doesn't fill it, the value is `null`, or `Endpoint.Parameterized` is missing | Implement `Endpoint.Parameterized` and call `.path('id', value)` |
| `Method does not exist or incorrect signature: void GetOn(String) from the type String` | A variable or field is named `endpoint`. Apex ignores upper and lower case, so it hides the class `Endpoint` | Give it another name |
| `The callout couldn't access the endpoint` | The name of the Named Credential is wrong, or it doesn't allow the namespace of the package | Check the name in `config()` and the allowed namespaces |
| `We couldn't access the credential(s)` | The user has no access to the External Credential | Assign a permission set with access to its principal |
| `Identifier name is reserved: date` | Apex doesn't allow the name of the JSON field, such as `date`, `number`, `currency`, `from` or `limit` | In a request, give the field another name and send a `Map<String, Object>` from `params()`. In a response, leave out `successResponseType(...)`. The facade method reads `bodyAsMap()`, or renames the field in the text of `httpResponse().getBody()` and calls `JSON.deserialize(...)` |
