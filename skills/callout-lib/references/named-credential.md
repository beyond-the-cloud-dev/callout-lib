# Callout Lib: Named Credential metadata

A system needs three pieces of metadata: an External Credential for the authentication, a Named Credential for the URL, and a permission set for the users who run the callouts. If the Named Credential is already in the org or in the project, use its name and skip this file, except for [The btcdev package](#the-btcdev-package).

These files are for a system without authentication, or with an API key. Both use the protocol `Custom`. `NoAuthentication` is not a protocol of an External Credential.

`externalCredentials/Billing.externalCredential-meta.xml`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<ExternalCredential xmlns="http://soap.sforce.com/2006/04/metadata">
    <authenticationProtocol>Custom</authenticationProtocol>
    <externalCredentialParameters>
        <parameterGroup>Integration</parameterGroup>
        <parameterName>Integration</parameterName>
        <parameterType>NamedPrincipal</parameterType>
        <sequenceNumber>1</sequenceNumber>
    </externalCredentialParameters>
    <label>Billing</label>
</ExternalCredential>
```

`namedCredentials/Billing.namedCredential-meta.xml`. The URL has no query string, unless it is the complete URL of a webhook:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<NamedCredential xmlns="http://soap.sforce.com/2006/04/metadata">
    <allowMergeFieldsInBody>false</allowMergeFieldsInBody>
    <allowMergeFieldsInHeader>false</allowMergeFieldsInHeader>
    <calloutStatus>Enabled</calloutStatus>
    <generateAuthorizationHeader>false</generateAuthorizationHeader>
    <label>Billing</label>
    <namedCredentialParameters>
        <parameterName>Url</parameterName>
        <parameterType>Url</parameterType>
        <parameterValue>https://billing.example.com/v1</parameterValue>
    </namedCredentialParameters>
    <namedCredentialParameters>
        <externalCredential>Billing</externalCredential>
        <parameterName>ExternalCredential</parameterName>
        <parameterType>Authentication</parameterType>
    </namedCredentialParameters>
    <namedCredentialType>SecuredEndpoint</namedCredentialType>
</NamedCredential>
```

`permissionsets/Billing.permissionset-meta.xml`. The principal is `<External Credential>-<parameterName>`. Assign the permission set to every user who runs the callouts, or they get `We couldn't access the credential(s)`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<PermissionSet xmlns="http://soap.sforce.com/2006/04/metadata">
    <externalCredentialPrincipalAccesses>
        <enabled>true</enabled>
        <externalCredentialPrincipal>Billing-Integration</externalCredentialPrincipal>
    </externalCredentialPrincipalAccesses>
    <hasActivationRequired>false</hasActivationRequired>
    <label>Billing</label>
</PermissionSet>
```

## API key

Let the Named Credential send the key, so that it is not in the code and not in the log. Set `allowMergeFieldsInHeader` to `true` and add the header:

```xml
<namedCredentialParameters>
    <parameterName>X-Api-Key</parameterName>
    <parameterType>HttpHeader</parameterType>
    <parameterValue>{!$Credential.Billing.ApiKey}</parameterValue>
    <sequenceNumber>1</sequenceNumber>
</namedCredentialParameters>
```

An admin enters the value of `ApiKey` in Setup, as an authentication parameter of the principal `Integration`. Tell the user about this step, because the value can't be deployed.

## The btcdev package

When Callout Lib is installed as a package, the Named Credential must allow its namespace. In Setup this is **Allowed Namespaces for Callouts**. In metadata it is one more parameter:

```xml
<namedCredentialParameters>
    <parameterName>AllowedManagedPackageNamespaces</parameterName>
    <parameterType>AllowedManagedPackageNamespaces</parameterType>
    <parameterValue>btcdev</parameterValue>
</namedCredentialParameters>
```
