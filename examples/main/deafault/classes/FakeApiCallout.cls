public with sharing class FakeApiCallout extends Callout implements Callout.Api {
    public static FakeApiCallout call() {
        return new FakeApiCallout();
    }

    public void config(Callout.ApiConfig config) {
        config.namedCredential('FakeApi').errorResponseType(FakeApiCallout.Error.class);
    }

    public FakeApiGetPosts.Response getPosts() {
        return (FakeApiGetPosts.Response) send(new FakeApiGetPosts()).body();
    }

    public FakeApiGetPost.Response getPost(Integer postId) {
        return (FakeApiGetPost.Response) send(new FakeApiGetPost(), postId).body();
    }

    public FakeApiCreatePost.Response createPost(FakeApiCreatePost.Request request) {
        return (FakeApiCreatePost.Response) send(new FakeApiCreatePost(), request).body();
    }

    public FakeApiUpdatePost.Response updatePost(FakeApiUpdatePost.Request request) {
        return (FakeApiUpdatePost.Response) send(new FakeApiUpdatePost(), request).body();
    }

    public FakeApiDeletePost.Response deletePost(Integer postId) {
        return (FakeApiDeletePost.Response) send(new FakeApiDeletePost(), postId).body();
    }

    public FakeApiSearchPosts.Response searchPosts(FakeApiSearchPosts.Request request) {
        return (FakeApiSearchPosts.Response) send(new FakeApiSearchPosts(), request).body();
    }

    public FakeApiGetComments.Response getComments(Integer postId) {
        return (FakeApiGetComments.Response) send(new FakeApiGetComments(), postId).body();
    }

    public FakeApiGetUsers.Response getUsers(FakeApiGetUsers.Request request) {
        return (FakeApiGetUsers.Response) send(new FakeApiGetUsers(), request).body();
    }

    public FakeApiGetUser.Response getUser(Integer userId) {
        return (FakeApiGetUser.Response) send(new FakeApiGetUser(), userId).body();
    }

    public FakeApiCreateUser.Response createUser(FakeApiCreateUser.Request request) {
        return (FakeApiCreateUser.Response) send(new FakeApiCreateUser(), request).body();
    }

    public FakeApiUpdateTodo.Response updateTodo(FakeApiUpdateTodo.Request request) {
        return (FakeApiUpdateTodo.Response) send(new FakeApiUpdateTodo(), request).body();
    }

    public FakeApiDeleteProduct.Response deleteProduct(Integer productId) {
        return (FakeApiDeleteProduct.Response) send(new FakeApiDeleteProduct(), productId).body();
    }

    public FakeApiLogin.Response login(FakeApiLogin.Request request) {
        return (FakeApiLogin.Response) send(new FakeApiLogin(), request).body();
    }

    public FakeApiUpdateUser.Response updateUser(FakeApiUpdateUser.Request request) {
        return (FakeApiUpdateUser.Response) send(new FakeApiUpdateUser(), request).body();
    }

    public FakeApiDeleteUser.Response deleteUser(Integer userId) {
        return (FakeApiDeleteUser.Response) send(new FakeApiDeleteUser(), userId).body();
    }

    public FakeApiGetProducts.Response getProducts(FakeApiGetProducts.Request request) {
        return (FakeApiGetProducts.Response) send(new FakeApiGetProducts(), request).body();
    }

    public FakeApiGetProduct.Response getProduct(Integer productId) {
        return (FakeApiGetProduct.Response) send(new FakeApiGetProduct(), productId).body();
    }

    public FakeApiCreateProduct.Response createProduct(FakeApiCreateProduct.Request request) {
        return (FakeApiCreateProduct.Response) send(new FakeApiCreateProduct(), request).body();
    }

    public FakeApiUpdateProduct.Response updateProduct(FakeApiUpdateProduct.Request request) {
        return (FakeApiUpdateProduct.Response) send(new FakeApiUpdateProduct(), request).body();
    }

    public FakeApiGetTodos.Response getTodos(FakeApiGetTodos.Request request) {
        return (FakeApiGetTodos.Response) send(new FakeApiGetTodos(), request).body();
    }

    public FakeApiCreateTodo.Response createTodo(FakeApiCreateTodo.Request request) {
        return (FakeApiCreateTodo.Response) send(new FakeApiCreateTodo(), request).body();
    }

    public FakeApiDeleteTodo.Response deleteTodo(Integer todoId) {
        return (FakeApiDeleteTodo.Response) send(new FakeApiDeleteTodo(), todoId).body();
    }

    public FakeApiCreateComment.Response createComment(FakeApiCreateComment.Request request) {
        return (FakeApiCreateComment.Response) send(new FakeApiCreateComment(), request).body();
    }

    public FakeApiRegister.Response register(FakeApiRegister.Request request) {
        return (FakeApiRegister.Response) send(new FakeApiRegister(), request).body();
    }

    public FakeApiGetProfile.Response getProfile() {
        return (FakeApiGetProfile.Response) send(new FakeApiGetProfile()).body();
    }

    public class Error {
        public String error;
        public String message;
    }
}
