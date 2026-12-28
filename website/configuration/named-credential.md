# Named Credential

Every request goes through a Named Credential, so each external system needs one. No Remote Site Setting is needed.

**Example**

```apex
public with sharing class FakeApiCallout implements Callout.Api {
    public Callout.ApiConfig config() {
        return Callout.NamedCredential('FakeApi');
    }
}
```

## NamedCredential

Start the settings of the [API](/callout/api) with the name of the Named Credential.

**Signature**

```apex
static Callout.ApiConfig NamedCredential(String name);
```

**Standard Apex**

```apex
HttpRequest request = new HttpRequest();
request.setEndpoint('callout:FakeApi/posts');
```

**Callout Lib**

```apex
Callout.NamedCredential('FakeApi'); // API
Endpoint.GetOn('/posts');           // Endpoint
```

## Setup

1. Create an **External Credential** with the authentication the system needs.
2. Create a **Named Credential** with the External Credential and the base URL of the system, without a query string. For a webhook, use the complete URL and an [empty path](/callout/endpoint#method-and-path).
3. Grant access to the External Credential's principal in a **Permission Set**, and assign it to the users who run the callouts.

With the unlocked package, the Named Credential must also allow the `btcdev` namespace. See [Use the Package](/installation#use-the-package).

## Secrets

Keep API keys and tokens out of the code. Add them to the Named Credential as a custom header with a formula, such as `{!'Bearer ' & $Credential.FakeApi.apiKey}`, and turn on **Allow Formulas in HTTP Header**. Salesforce fills in the value when it sends the request, so neither the source nor your [logger](/advanced/logger) contains it.

::: warning
With **Allow Formulas in HTTP Header** on, Salesforce evaluates `{!...}` in every header of the request. With **Allow Formulas in HTTP Body**, it does so in the body too. A user who types `{!$Credential.FakeApi.apiKey}` could then send your key, so keep text from users out of the parts that allow formulas.

Formulas do not work in the path, the query and a [form](/callout/params#bodyasform), because Callout Lib URL-encodes their values.
:::
