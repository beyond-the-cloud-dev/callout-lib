# Transactions

How callouts work together with DML, and which limits apply.

## DML Before a Callout

Salesforce allows no callout after uncommitted DML in the same transaction. This fails with `You have uncommitted work pending`:

```apex
insert account;
FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
```

Make the callouts first, and save the records after the last one:

```apex
FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
insert account;
```

- DML in a [logger](/advanced/logger#when-the-logger-runs) counts too.
- An [org mock](/mocking/org-mocks) does not check this, so code that works in a scratch org or sandbox can fail against the real system. Test the order of DML and callouts without a default org mock.

## Limits

- A transaction can make 100 callouts and wait 120 seconds for them in total.
- Callout Lib runs two SOQL queries when a transaction first uses it: one detects the type of the org, the other finds your [logger](/advanced/logger).
