# Installation

## Install via Unlocked Package

<!---
sf package version create --package "Callout Lib" --target-dev-hub beyondthecloud-prod --installation-key-bypass --wait 30 --code-coverage

sf package version promote --package "Callout Lib@0.1.0"  --target-dev-hub beyondthecloud-prod
--->

**1.** Install [HTTP Mock Lib](https://httpmock.beyondthecloud.dev/) 1.4.0 first, because Callout Lib depends on it: [Sandbox](https://test.salesforce.com/packaging/installPackage.apexp?p0=04tP6000003xk57IAA) or [Production](https://login.salesforce.com/packaging/installPackage.apexp?p0=04tP6000003xk57IAA).

**2.** Install the Callout Lib unlocked package with `btcdev` namespace to your Salesforce environment:

`/packaging/installPackage.apexp?p0=04tP6000003xt8PIAQ`

<a href="https://test.salesforce.com/packaging/installPackage.apexp?p0=04tP6000003xt8PIAQ" target="_blank" style="display: inline-block; background-color: #1976d2; color: white; padding: 10px 20px; text-decoration: none; border-radius: 4px; margin-right: 10px;">
    <p style="margin: 0px;">Install on Sandbox</p>
</a>

<a href="https://login.salesforce.com/packaging/installPackage.apexp?p0=04tP6000003xt8PIAQ" target="_blank" style="display: inline-block; background-color: #d32f2f; color: white; padding: 10px 20px; text-decoration: none; border-radius: 4px;">
    <p style="margin: 0px;">Install on Production</p>
</a>

## Copy and Deploy

::: info
If your org already has its own class with one of these names, such as `Endpoint`, use the [unlocked package](#install-via-unlocked-package) instead, because a deployment would replace your class.
:::

**Apex**

- [`Callout.cls`](https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/force-app/main/default/classes/Callout.cls)
- [`Endpoint.cls`](https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/force-app/main/default/classes/Endpoint.cls)
- [`CalloutTest.cls`](https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/force-app/main/default/classes/CalloutTest.cls)
- [`EndpointTest.cls`](https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/force-app/main/default/classes/EndpointTest.cls)
- [`HttpMock.cls`](https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/force-app/main/default/classes/dependencies/HttpMock.cls) from [HTTP Mock Lib](https://httpmock.beyondthecloud.dev/)

Or deploy them from the repository:

```bash
git clone https://github.com/beyond-the-cloud-dev/callout-lib.git
cd callout-lib

sf project deploy start --source-dir force-app --target-org <your-org>
```
