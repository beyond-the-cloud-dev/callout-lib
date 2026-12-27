# Compression

Send the request body in gzip format.

## compressed

**Signature**

```apex
EndpointConfig compressed();
```

**Standard Apex**

```apex
HttpRequest request = new HttpRequest();
request.setCompressed(true);
```

**Callout Lib**

```apex
Callout.PostOn('/posts').compressed();
```

The external system must accept gzip. Compressed responses need no option.
