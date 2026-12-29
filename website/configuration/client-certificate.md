# Client Certificate

## clientCertificateName

**Signature**

```apex
Callout.ApiConfig clientCertificateName(String certificateName); // All endpoints
Endpoint.Config clientCertificateName(String certificateName);   // One endpoint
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
Endpoint.GetOn('/users').clientCertificateName('SapUsersCertificate');
```

- Use the unique name from **Certificate and Key Management** in Setup.
- The endpoint wins over the API.
