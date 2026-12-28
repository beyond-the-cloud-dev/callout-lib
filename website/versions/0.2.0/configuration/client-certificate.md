# Client Certificate

Send a client certificate to an external system that asks for one.

## clientCertificateName

**Signature**

```apex
EndpointConfig clientCertificateName(String certificateName);
```

**Standard Apex**

```apex
HttpRequest request = new HttpRequest();
request.setClientCertificateName('SapCertificate');
```

**Callout Lib**

```apex
Callout.GetOn('/users').clientCertificateName('SapCertificate');
```

The name is the unique name of the certificate in **Certificate and Key Management** in Setup.
