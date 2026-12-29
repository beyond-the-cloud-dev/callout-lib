# Installation

Callout Lib is two Apex classes, `Callout` and `Endpoint`, with API version 68.0. It needs [HTTP Mock Lib](https://httpmock.beyondthecloud.dev), which its [test mocks](/0.3.0/mocking/unit-tests) use. Each external system also needs a [Named Credential](/0.3.0/configuration/named-credential).

::: info
The unlocked package has the `btcdev` namespace: `btcdev.Callout` and `btcdev.Endpoint`. The copied classes have none: `Callout` and `Endpoint`. The code in this documentation has no namespace, except under [Use the Package](#use-the-package).
:::

## Install via Unlocked Package

<!---
sf package version create --package "Callout Lib" --target-dev-hub beyondthecloud-prod --installation-key-bypass --wait 30 --code-coverage

sf package version promote --package "Callout Lib@0.1.0"  --target-dev-hub beyondthecloud-prod
--->

**1.** Install HTTP Mock Lib 1.4.0 first, because Callout Lib depends on it: [Sandbox](https://test.salesforce.com/packaging/installPackage.apexp?p0=04tP6000003xk57IAA) or [Production](https://login.salesforce.com/packaging/installPackage.apexp?p0=04tP6000003xk57IAA).

**2.** Install Callout Lib:

`/packaging/installPackage.apexp?p0=04tP6000003xlPNIAY`

<a href="https://test.salesforce.com/packaging/installPackage.apexp?p0=04tP6000003xlPNIAY" target="_blank" style="display: inline-block; background-color: #1976d2; color: white; padding: 10px 20px; text-decoration: none; border-radius: 4px; margin-right: 10px;">
    <p style="margin: 0px;">Install on Sandbox</p>
</a>

<a href="https://login.salesforce.com/packaging/installPackage.apexp?p0=04tP6000003xlPNIAY" target="_blank" style="display: inline-block; background-color: #d32f2f; color: white; padding: 10px 20px; text-decoration: none; border-radius: 4px;">
    <p style="margin: 0px;">Install on Production</p>
</a>

### Use the Package

The package has its own namespace, so your code needs a few more things:

| Do this                                                                                                                                                                                                       | Without it                                                                         |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| Write `btcdev.Callout` and `btcdev.Endpoint` instead of `Callout` and `Endpoint`.                                                                                                                             | The code does not compile.                                                         |
| Add `btcdev` to **Allowed Namespaces for Callouts** on the Named Credential.                                                                                                                                  | The callout fails with `The callout couldn't access the endpoint`.                 |
| Add `@JsonAccess(deserializable='always')` to the response and error classes, and `@JsonAccess(serializable='always')` to a request class that you send as a JSON body. The classes they contain need it too. | `Type cannot be deserialized`, `Type cannot be serialized`, or a `null` `error()`. |
| Declare your [logger](/0.3.0/advanced/logger) `global`.                                                                                                                                                             | Nothing is logged.                                                                 |
| Mock with `btcdev.Callout.mock()` in [tests](/0.3.0/mocking/unit-tests), and check requests with `btcdev.HttpMock`. Your own `Test.setMock()` has no effect.                                                        | The test fails, because it makes a real callout.                                   |

```apex
public with sharing class FakeApiGetPost implements btcdev.Endpoint.Definition, btcdev.Endpoint.Parameterized {
    public btcdev.Callout.Api api() {
        return new FakeApiCallout();
    }

    public btcdev.Endpoint.Config config() {
        return btcdev.Endpoint.GetOn('/posts/{postId}')
            .successResponseType(FakeApiGetPost.Response.class);
    }

    public btcdev.Endpoint.Params params(Object postId) {
        return btcdev.Endpoint.Params().path('postId', postId);
    }

    @JsonAccess(deserializable='always')
    public class Response {
        public Integer id;
        public String title;
    }
}
```

When you give a mock an object instead of JSON text, its class needs `serializable='always'` too.

## Copy and Deploy

**Apex**

- [`Callout.cls`](https://github.com/beyond-the-cloud-dev/callout-lib/blob/80e5a3670581857ddbe0e2d018f72c2550adad51/force-app/main/default/classes/Callout.cls)
- [`Endpoint.cls`](https://github.com/beyond-the-cloud-dev/callout-lib/blob/80e5a3670581857ddbe0e2d018f72c2550adad51/force-app/main/default/classes/Endpoint.cls)
- [`CalloutTest.cls`](https://github.com/beyond-the-cloud-dev/callout-lib/blob/80e5a3670581857ddbe0e2d018f72c2550adad51/force-app/main/default/classes/CalloutTest.cls)
- [`EndpointTest.cls`](https://github.com/beyond-the-cloud-dev/callout-lib/blob/80e5a3670581857ddbe0e2d018f72c2550adad51/force-app/main/default/classes/EndpointTest.cls)
- [`HttpMock.cls`](https://github.com/beyond-the-cloud-dev/callout-lib/blob/80e5a3670581857ddbe0e2d018f72c2550adad51/force-app/main/default/classes/dependencies/HttpMock.cls) from HTTP Mock Lib

Or deploy them from the repository:

```bash
git clone https://github.com/beyond-the-cloud-dev/callout-lib.git
cd callout-lib

sf project deploy start --source-dir force-app --target-org <your-org>
```

If your org already has its own class with one of these names, such as `Endpoint`, use the [unlocked package](#install-via-unlocked-package) instead, because a deployment would replace your class.
