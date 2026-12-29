# Method and Path

`config()` starts with the HTTP method and the path: [`GetOn`](/callout/get), [`PostOn`](/callout/post), [`PutOn`](/callout/put), [`PatchOn`](/callout/patch) or [`DeleteOn`](/callout/delete).

**Example**

```apex
Endpoint.GetOn('/posts/{postId}');
```

- The path is relative to the URL of the [Named Credential](/configuration/named-credential).
- Use an empty path, such as `PostOn('')`, when the Named Credential holds the complete URL, for example of a webhook. If that URL has a query string, do not add parameters with `query()`.
- Placeholders in braces take their values from the [request params](/callout/params#path).
- A fixed query string can stay in the path, such as `/posts?status=published`. Parameters from [`query()`](/callout/params#query) are added to it.
