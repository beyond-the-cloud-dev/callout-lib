# Named Credential

Each external system needs a Named Credential.

## NamedCredential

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
2. Create a **Named Credential** with the External Credential and the base URL of the system, without a query string. For a webhook, use the complete URL and an [empty path](/configuration/method-and-path).
3. Grant access to the External Credential's principal in a **Permission Set**, and assign it to the users who run the callouts.

With the unlocked package, the Named Credential must also allow the `btcdev` namespace: add it to **Allowed Namespaces for Callouts**.

## Secrets

Keep API keys and tokens out of the code. Add them to the Named Credential as a custom header with a formula, such as `{!'Bearer ' & $Credential.FakeApi.apiKey}`, and turn on **Allow Formulas in HTTP Header**. Your [logger](/advanced/logger) does not see the value.

::: warning
Salesforce then evaluates `{!...}` in every header, and with **Allow Formulas in HTTP Body** in the body too. A user who types `{!$Credential.FakeApi.apiKey}` could send your key, so keep text from users out of these parts.

Formulas do not work in the path, the query and a [form](/callout/params#bodyasform), because their values are URL-encoded.
:::
