# Installation

Callout Lib is one Apex class, `Callout`. It needs [HTTP Mock Lib](https://httpmock.beyondthecloud.dev) for [unit tests](/guide/unit-tests), and Salesforce API version 68.0.

There are two versions:

- **[Unlocked package](#install-via-unlocked-package)**, with the `btcdev` namespace: `btcdev.Callout`.
- **[Source](#deploy-from-the-repository)**, without a namespace: `Callout`. The code in this documentation uses this version.

## Install via Unlocked Package

<!---
sf package version create --package "Callout Lib" --target-dev-hub beyondthecloud-prod --installation-key-bypass --wait 30 --code-coverage

sf package version promote --package "Callout Lib@0.1.0"  --target-dev-hub beyondthecloud-prod
--->

**1.** Install HTTP Mock Lib 1.3.0 first, because Callout Lib depends on it: [Sandbox](https://test.salesforce.com/packaging/installPackage.apexp?p0=04tP6000003dnS9IAI) or [Production](https://login.salesforce.com/packaging/installPackage.apexp?p0=04tP6000003dnS9IAI).

**2.** Install Callout Lib:

`/packaging/installPackage.apexp?p0=04tP6000003xdLNIAY`

<a href="https://test.salesforce.com/packaging/installPackage.apexp?p0=04tP6000003xdLNIAY" target="_blank" style="display: inline-block; background-color: #1976d2; color: white; padding: 10px 20px; text-decoration: none; border-radius: 4px; margin-right: 10px;">
    <p style="margin: 0px;">Install on Sandbox</p>
</a>

<a href="https://login.salesforce.com/packaging/installPackage.apexp?p0=04tP6000003xdLNIAY" target="_blank" style="display: inline-block; background-color: #d32f2f; color: white; padding: 10px 20px; text-decoration: none; border-radius: 4px;">
    <p style="margin: 0px;">Install on Production</p>
</a>

### Use the Package

The package runs in its own namespace, so your code needs a few things that the source version does not:

| Do this                                                                                                                                              | Without it                                                                         |
| ---------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| Write `btcdev.Callout` instead of `Callout`.                                                                                                         | The code does not compile.                                                         |
| Add `btcdev` to **Allowed Namespaces for Callouts** on the Named Credential.                                                                         | The callout fails with `The callout couldn't access the endpoint`.                 |
| Add `@JsonAccess(serializable='always' deserializable='always')` to the request, response and error classes, and to every class they contain.        | `Type cannot be serialized`, `Type cannot be deserialized`, or a `null` `error()`. |
| Declare your [logger](/guide/logging) `global`.                                                                                                      | Nothing is logged.                                                                 |
| Mock with `btcdev.Callout.mock()` in [tests](/guide/unit-tests), and check requests with `btcdev.HttpMock`. Your own `Test.setMock()` has no effect. | The test fails, because it makes a real callout.                                   |

```apex
public with sharing class FakeApiGetPost implements btcdev.Callout.Endpoint, btcdev.Callout.Parameterized {
    public btcdev.Callout.EndpointConfig config() {
        return btcdev.Callout.GetOn('/posts/{postId}')
            .successResponseType(FakeApiGetPost.Response.class);
    }

    public btcdev.Callout.Api api() {
        return new FakeApiCallout();
    }

    public btcdev.Callout.Params params(Object postId) {
        return btcdev.Callout.Params().path('postId', postId);
    }

    @JsonAccess(serializable='always' deserializable='always')
    public class Response {
        public Integer id;
        public String title;
    }
}
```

## Deploy from the Repository

```bash
git clone https://github.com/beyond-the-cloud-dev/callout-lib.git
cd callout-lib

sf project deploy start --source-dir force-app --target-org <your-org>
```

## Copy into Your Project

Copy these classes, with their `-meta.xml` files, from [`force-app/main/default/classes`](https://github.com/beyond-the-cloud-dev/callout-lib/tree/main/force-app/main/default/classes):

- `Callout.cls`
- `CalloutTest.cls`: the tests that cover `Callout`
- `dependencies/HttpMock.cls`: HTTP Mock Lib

## Named Credentials

Callout Lib sends every request through a Named Credential, so each external system needs one. No Remote Site Setting is needed.

1. Create an **External Credential** with the authentication the system needs.
2. Create a **Named Credential** with the External Credential and the base URL of the system, without a query string.
3. Grant access to the External Credential's principal in a **Permission Set**, and assign it to the users who run the callouts.

The facade then names the Named Credential:

```apex
public Callout.ApiConfig config() {
    return Callout.NamedCredential('FakeApi');
}
```

## Try the Examples

The repository has [examples](/examples) with a Named Credential for a public test API. They use the source version. Deploy them to a scratch org or sandbox and assign the permission set:

```bash
sf project deploy start --source-dir force-app --source-dir examples --target-org <your-org>
sf org assign permset --name FakeApi --target-org <your-org>
```

```apex
// Anonymous Apex
FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
System.debug(post.title);
```

In a scratch org, `FakeApiGetPost` answers with its default [org mock](/guide/org-mocks) instead of calling the API.
