import { createMarkdownRenderer } from 'vitepress';

// Both versions of every example were compiled and tested in a scratch org.
// Do the same when you change them.
const examples = [
    {
        library: 'Callout Lib',
        repo: 'callout-lib',
        prompt: 'Search posts by keyword and author. Both filters are optional.',
        skill: 'callout-lib',
        before: {
            thought: 'Both filters are optional. I check each one, encode it and build the query string by hand.',
            code: `List<String> parameters = new List<String>();

if (keyword != null) {
    parameters.add(
        'search=' + EncodingUtil.urlEncode(keyword, 'UTF-8')
    );
}
if (author != null) {
    parameters.add(
        'author=' + EncodingUtil.urlEncode(author, 'UTF-8')
    );
}

HttpRequest request = new HttpRequest();
request.setMethod('GET');
request.setEndpoint(
    'callout:FakeApi/posts?' + String.join(parameters, '&')
);

HttpResponse response = new Http().send(request);

if (response.getStatusCode() >= 400) {
    throw new CalloutException(response.getBody());
}

return (Response) JSON.deserialize(
    response.getBody(),
    Response.class
);`
        },
        after: {
            thought: 'Both filters are optional. Callout Lib encodes them and skips the ones that are null.',
            code: `public Callout.EndpointConfig config() {
    return Callout.GetOn('/posts')
        .successResponseType(FakeApiSearchPosts.Response.class);
}

public Callout.Params params(Object input) {
    Request request = (Request) input;
    return Callout.Params()
        .query('search', request.keyword)
        .query('author', request.author);
}`
        }
    }
];

export default {
    async load() {
        const md = await createMarkdownRenderer(process.cwd());
        const render = ({ thought, code }) => ({
            thought,
            lines: code.split('\n').length,
            html: md.render('```apex:no-line-numbers\n' + code + '\n```')
        });

        return {
            title: 'Your AI agent can write Callout Lib code',
            intro: 'Add the free skill, and Claude Code, Cursor, Codex or GitHub Copilot knows the library.',
            examples: examples.map(example => ({
                ...example,
                before: render(example.before),
                after: render(example.after)
            }))
        };
    }
};
