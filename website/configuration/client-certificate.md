# Client Certificate

Send a client certificate to an external system that asks for one.

## clientCertificateName

**Signature**

```apex
ApiConfig clientCertificateName(String certificateName);      // All endpoints
EndpointConfig clientCertificateName(String certificateName); // One endpoint
```

**Standard Apex**

```apex
HttpRequest request = new HttpRequest();
request.setClientCertificateName('SapCertificate');
```

**Callout Lib**

```apex
// API
Callout.NamedCredential('Sap').clientCertificateName('SapCertificate');

// Endpoint
Callout.GetOn('/users').clientCertificateName('SapUsersCertificate');
```

- The name is the unique name of the certificate in **Certificate and Key Management** in Setup.
- The endpoint wins over the API.
