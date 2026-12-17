public with sharing class FakeApiCallout extends Callout implements Callout.Api {
    public Callout.ApiConfig config() {
        return Callout.ApiConfig.namedCredential('FakeApi').errorResponseType(FakeApiCallout.Error.class);
    }

    public static FakeApiGetPosts.Response getPosts() {
        return (FakeApiGetPosts.Response) Callout.send(new FakeApiGetPosts()).body();
    }

    public static FakeApiGetPost.Response getPost(Integer postId) {
        return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId).body();
    }

    public static FakeApiCreatePost.Response createPost(FakeApiCreatePost.Request request) {
        return (FakeApiCreatePost.Response) Callout.send(new FakeApiCreatePost(), request).body();
    }

    public static FakeApiUpdatePost.Response updatePost(FakeApiUpdatePost.Request request) {
        return (FakeApiUpdatePost.Response) Callout.send(new FakeApiUpdatePost(), request).body();
    }

    public static FakeApiDeletePost.Response deletePost(Integer postId) {
        return (FakeApiDeletePost.Response) Callout.send(new FakeApiDeletePost(), postId).body();
    }

    public static FakeApiSearchPosts.Response searchPosts(FakeApiSearchPosts.Request request) {
        return (FakeApiSearchPosts.Response) Callout.send(new FakeApiSearchPosts(), request).body();
    }

    public static FakeApiGetComments.Response getComments(Integer postId) {
        return (FakeApiGetComments.Response) Callout.send(new FakeApiGetComments(), postId).body();
    }

    public static FakeApiGetUsers.Response getUsers(FakeApiGetUsers.Request request) {
        return (FakeApiGetUsers.Response) Callout.send(new FakeApiGetUsers(), request).body();
    }

    public static FakeApiGetUser.Response getUser(Integer userId) {
        return (FakeApiGetUser.Response) Callout.send(new FakeApiGetUser(), userId).body();
    }

    public static FakeApiCreateUser.Response createUser(FakeApiCreateUser.Request request) {
        return (FakeApiCreateUser.Response) Callout.send(new FakeApiCreateUser(), request).body();
    }

    public static FakeApiUpdateTodo.Response updateTodo(FakeApiUpdateTodo.Request request) {
        return (FakeApiUpdateTodo.Response) Callout.send(new FakeApiUpdateTodo(), request).body();
    }

    public static FakeApiDeleteProduct.Response deleteProduct(Integer productId) {
        return (FakeApiDeleteProduct.Response) Callout.send(new FakeApiDeleteProduct(), productId).body();
    }

    public static FakeApiLogin.Response login(FakeApiLogin.Request request) {
        return (FakeApiLogin.Response) Callout.send(new FakeApiLogin(), request).body();
    }

    public static FakeApiUpdateUser.Response updateUser(FakeApiUpdateUser.Request request) {
        return (FakeApiUpdateUser.Response) Callout.send(new FakeApiUpdateUser(), request).body();
    }

    public static FakeApiDeleteUser.Response deleteUser(Integer userId) {
        return (FakeApiDeleteUser.Response) Callout.send(new FakeApiDeleteUser(), userId).body();
    }

    public static FakeApiGetProducts.Response getProducts(FakeApiGetProducts.Request request) {
        return (FakeApiGetProducts.Response) Callout.send(new FakeApiGetProducts(), request).body();
    }

    public static FakeApiGetProduct.Response getProduct(Integer productId) {
        return (FakeApiGetProduct.Response) Callout.send(new FakeApiGetProduct(), productId).body();
    }

    public static FakeApiCreateProduct.Response createProduct(FakeApiCreateProduct.Request request) {
        return (FakeApiCreateProduct.Response) Callout.send(new FakeApiCreateProduct(), request).body();
    }

    public static FakeApiUpdateProduct.Response updateProduct(FakeApiUpdateProduct.Request request) {
        return (FakeApiUpdateProduct.Response) Callout.send(new FakeApiUpdateProduct(), request).body();
    }

    public static FakeApiGetTodos.Response getTodos(FakeApiGetTodos.Request request) {
        return (FakeApiGetTodos.Response) Callout.send(new FakeApiGetTodos(), request).body();
    }

    public static FakeApiCreateTodo.Response createTodo(FakeApiCreateTodo.Request request) {
        return (FakeApiCreateTodo.Response) Callout.send(new FakeApiCreateTodo(), request).body();
    }

    public static FakeApiDeleteTodo.Response deleteTodo(Integer todoId) {
        return (FakeApiDeleteTodo.Response) Callout.send(new FakeApiDeleteTodo(), todoId).body();
    }

    public static FakeApiCreateComment.Response createComment(FakeApiCreateComment.Request request) {
        return (FakeApiCreateComment.Response) Callout.send(new FakeApiCreateComment(), request).body();
    }

    public static FakeApiRegister.Response register(FakeApiRegister.Request request) {
        return (FakeApiRegister.Response) Callout.send(new FakeApiRegister(), request).body();
    }

    public static FakeApiGetProfile.Response getProfile() {
        return (FakeApiGetProfile.Response) Callout.send(new FakeApiGetProfile()).body();
    }

    public class Error {
        public String error;
        public String message;
    }
}