public abstract without sharing class Callout implements Callable {
    public interface Request {
        Callable request();
    }

    public interface Callable {

    }

    protected Callout(String externalCredential) {

    }

    protected void call() {
        HttpRequest request = new HttpRequest();

        request.setEndpoint('https://example.com');
        request.setMethod('GET');
        request.setHeader('Content-Type', 'application/json');
        request.setBody('{}');
        

        HttpResponse response = new Http().send(request);

        System.debug(response.getBody());
    }
}





public class SapCallout implements Callout {
    public CalloutItem CreateUser = new CreateUser();
    // other possible callouts here

    // SapCallout class should have some default and errors handling etc.

    public class CreateUser implements CalloutItem {
        public Callout callout() {
            return new SapCallout();
        }

        public Object call(Object data) {
            return null;
        }
    }
}

public abstract class Callout {
    public interface Orchestrator {}
    public interface Item {}
}

public class SapCallout extends Callout implements Callout.Orchestrator {}

public class SapCreateUser implements Callout.Item {
    public System.Type getRequestDTO() {
        return CreateUserRequest.class;
    }

    public System.Type getResponseDTO() {
        return CreatedUserResponse.class;
    }

    public System.Type requestAdapter() {
        return CreateUserRequestAdapter.class;
    }

    public System.Type responseAdapter() {
        return CreatedUserResponseAdapter.class;
    }

    public class CreateUserRequest {
        public String username;
        public String email;
    }

    public class CreatedUserResponse {
        public String userId;
        public String username;
        public String email;
    }

    public class CreateUserRequestAdapter {
        public static CreateUserRequest adapt(Object data) {
            // Implement the adaptation logic here
            return (CreateUserRequest) data;
        }
    }

    public class CreatedUserResponseAdapter {
        public static CreatedUserResponse adapt(Object data) {
            // Implement the adaptation logic here
            return (CreatedUserResponse) data;
        }
    }
}


SapCallout.createUser()

// I want to have Facade e.g. SapCallout, MicrosoftCallout, GoogleCallout etc.
// All facades should have the same interface so I can query it using ApexImplementorType
// I want small, separated classes eg. SapCreateUser, MicrosoftCreateUser, GoogleCreateUser etc.
// Each small class can have its own specific implementation details and logic.
// Each small class can have DTOs or other data structures specific to its implementation.
// I would like to have methods that returns DTOs and take DTOs as input so developers know exactly what to send
// but for that we would need another interface - adapter that would convert input to DTO
// DTOs should be put as inner class of Callout.Item
// Not every request has body, it can be request params
// Not every request has response, it can be just status 202 that accepted
// The same path can be called with different methods GET, POST, PUT, DELETE etc.
// Callout.Item should have a possibility to override some of parents callout properties eg. timeout, etc.
// I want that all callouts are called via facade eg. SapCallout, callout.item e.g shoudn't be called directly SapCreateUser


// What should keep Callout parent?
// named credentials
// error handling
// problems with authorization handling
// default retry

// What differes from children? 

// path, payload, response, method, timeout, headers, params
