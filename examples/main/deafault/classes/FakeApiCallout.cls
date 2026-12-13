public with sharing class FakeApiCallout extends Callout implements Callout.Orchestrator {
    public Callout.Settings settings() {
        return Callout.namedCredential('FakeApi');
    }

    public static FakeApiGetPosts.Response getPosts() {
        return (FakeApiGetPosts.Response) Callout.send(new FakeApiGetPosts());
    }

    public static FakeApiGetPost.Response getPost(Integer postId) {
        return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId);
    }

    public static FakeApiCreatePost.Response createPost(FakeApiCreatePost.Request request) {
        return (FakeApiCreatePost.Response) Callout.send(new FakeApiCreatePost(), request);
    }

    public static FakeApiUpdatePost.Response updatePost(FakeApiUpdatePost.Request request) {
        return (FakeApiUpdatePost.Response) Callout.send(new FakeApiUpdatePost(), request);
    }

    public static FakeApiDeletePost.Response deletePost(Integer postId) {
        return (FakeApiDeletePost.Response) Callout.send(new FakeApiDeletePost(), postId);
    }

    public static FakeApiSearchPosts.Response searchPosts(FakeApiSearchPosts.Request request) {
        return (FakeApiSearchPosts.Response) Callout.send(new FakeApiSearchPosts(), request);
    }

    public static FakeApiGetComments.Response getComments(Integer postId) {
        return (FakeApiGetComments.Response) Callout.send(new FakeApiGetComments(), postId);
    }

    public static FakeApiGetUsers.Response getUsers(FakeApiGetUsers.Request request) {
        return (FakeApiGetUsers.Response) Callout.send(new FakeApiGetUsers(), request);
    }

    public static FakeApiGetUser.Response getUser(Integer userId) {
        return (FakeApiGetUser.Response) Callout.send(new FakeApiGetUser(), userId);
    }

    public static FakeApiCreateUser.Response createUser(FakeApiCreateUser.Request request) {
        return (FakeApiCreateUser.Response) Callout.send(new FakeApiCreateUser(), request);
    }

    public static FakeApiUpdateTodo.Response updateTodo(FakeApiUpdateTodo.Request request) {
        return (FakeApiUpdateTodo.Response) Callout.send(new FakeApiUpdateTodo(), request);
    }

    public static FakeApiDeleteProduct.Response deleteProduct(Integer productId) {
        return (FakeApiDeleteProduct.Response) Callout.send(new FakeApiDeleteProduct(), productId);
    }

    public static FakeApiLogin.Response login(FakeApiLogin.Request request) {
        return (FakeApiLogin.Response) Callout.send(new FakeApiLogin(), request);
    }
}