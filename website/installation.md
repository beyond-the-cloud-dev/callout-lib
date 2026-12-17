# Installation

Callout Lib is one Apex class, `Callout`, without a namespace. It compiles against one test class, `HttpMock` from [HTTP Mock Lib](https://httpmock.beyondthecloud.dev), which [`Callout.mock()`](/guide/org-mocks#unit-tests) uses in Apex tests. Deploy both to your org from the repository, or copy them into your own project.

::: info
Callout Lib is distributed as source for now. It requires Salesforce API version 68.0.
:::

## Deploy from the Repository

```bash
git clone https://github.com/beyond-the-cloud-dev/callout-lib.git
cd callout-lib

sf project deploy start --source-dir force-app --target-org <your-org>
```

## Copy into Your Project

Copy these files from [`force-app/main/default/classes`](https://github.com/beyond-the-cloud-dev/callout-lib/tree/main/force-app/main/default/classes) into the classes folder of your project:

- `Callout.cls`
- `Callout.cls-meta.xml`
- `dependencies/HttpMock.cls`
- `dependencies/HttpMock.cls-meta.xml`

## Named Credentials

Callout Lib sends every request to `callout:<Named Credential><path>`, so each external system needs a Named Credential. No Remote Site Setting is needed.

1. Create an **External Credential** with the authentication the system needs.
2. Create a **Named Credential** with the base URL of the system and the External Credential.
3. Grant access to the External Credential's principal in a **Permission Set**, and assign it to the users who run the callouts.

The facade then names the Named Credential:

```apex
public Callout.ApiConfig config() {
    return Callout.ApiConfig.namedCredential('FakeApi');
}
```

The repository ships a working setup in [`examples/main/deafault`](https://github.com/beyond-the-cloud-dev/callout-lib/tree/main/examples/main/deafault): the `FakeApi` Named Credential, an External Credential with an anonymous principal and the `FakeApi` permission set.

## Try the Examples

Deploy the library with the examples to a scratch org or sandbox, assign the permission set and make a callout:

```bash
sf project deploy start --source-dir force-app --source-dir examples --target-org <your-org>
sf org assign permset --name FakeApi --target-org <your-org>
```

```apex
// Anonymous Apex
FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
System.debug(post.title);
```

In a scratch org, `FakeApiGetPost` answers with its default [org mock](/guide/org-mocks) instead of calling the API. See [Examples](/examples) for all endpoints.
