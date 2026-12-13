public with sharing class FakeApiCallout extends Callout implements Callout.Orchestrator {
    public Callout.Settings settings() {
        return Callout.namedCredential('FakeApi');
    }

    public FakeApiGetPosts.Response getPosts() {
        return (FakeApiGetPosts.Response) Callout.send(new FakeApiGetPosts());
    }
}