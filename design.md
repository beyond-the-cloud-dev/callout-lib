Callout Lib Assumptions:

1. I want endpoints to be discoverable, so I can display them in an "Integration" tab. To do this, the facade classes should implement the same interface, e.g. `Callout.Orchestrator`, so I can query them using `ApexTypeImplementor`. Additionally, I want a `Callout.Item` (or `Callout.Endpoint`) interface, so I can query the concrete callouts as well, display their endpoints, and in the future also track how many callouts were made.
2. I want facades, e.g. `SapCallout`, `MicrosoftCallout`, `GoogleCallout`, and all callouts should be made through them, so that anyone reading the code can easily see that a callout is made in a particular place without checking the implementation.
3. The parent class (the facade) should hold the base config, such as named credentials, error handling, authorization handling, etc., but child classes (`Callout.Item`) should be able to override some of that config.
4. I want to be able to mock callout responses in scratch orgs and switch the mocks on or off when needed. Scratch orgs are usually not connected to external services, and mocked callouts help with testing.
5. I want small, separate classes, e.g. `SapCreateUser`, `MicrosoftCreateUser`, `GoogleCreateUser`. Each small class can have its own implementation details and logic, and its own DTOs or other data structures specific to its callout.
6. I want to have an "Integration" tab. The tab should show the endpoint like swagger - so we it's also auto-generated documentation of endpoints:
> NamedCredentials/Main endpoint
    > [Method][Path]
        > body
        > description
        > response [mocked response?]
        > parameter content type
7. The "Integration" tab should also show what endpoints are mocked, which endpoints are not, connection status.
8. [TO THINK] I would rather not use custom metadata and configure interfaces to cover it.
9. Maybe it should be integrated with HttpMock Lib, so mocking callouts in unit tests is simple. 
10. Methods in the fasade can be overloaded with different params - the mapping/adoption should be made in Callout.Item class.

```java
public class Callout {
    public Config Config {
        get {
            return new ConfigClass();
        }
    }

    public interface Config {
        Config getOn(String path);
        Config postOn(String path);
        // etc

        Config description(String endpointDescription);
        Config timeout(Integer timeout);
        Config responseType(System.Type responseTypeClass);
        // etc other options
    }

    public interface Settings {
        Settings namedCredentials();
        // etc
    }

    public interface Orchestrator {
        // default settings
    }

    public interface Item {
        public Orchestrator partOfOrchestrator();
        public Config config();
        public Object params();
    }

    private ConfigClass implements Config {

    }
}

public class SapCallout extends Callout implements Callout.Orchestrator {
    public Callout.Settings settings() {
        // default callout settings like named credentials
    }
    
    // call

    public Callout action(...) {
        get(action/orClassType);
    }

    // or 

    public SapCreateUser.Response createUser(params) {
        return SapCreateUser.call(params);
    }

    public static SapDeleteUser.Response deleteUser(Id userId) {
        return SapDeleteUser.call(userId);
    }
}

public class SapCreateUser implements Callout.Item {
    public Orchestrator partOfOrchestrator() {
        return new SapCallout();
    }

    public Callout.Config config() {
        return Callout.Config
            .getOn('/user/{userId}')
            .description('Returns one user, or null when SAP does not know it.')
            .responseType(Response.class);
    }

    public Object withParams(Object params) {
        Map<String, Object> params1 = (Map<String, Object>) params; 
        
        Request request = new Request();
        request.field1 = params.field1;
        
        return request;
    }

    public Response send() {

    }

    public class Request {
        // ..
    }

    public class Response {
        // ..
    }
}

// Usage
SapCallout.action('createUser').params(params/DTO?).call(); 
// this approach has some stracture compare to methods
// the problem that we always need to cast response (SapCreateUser.Response) 
SapCreateUser.Response response = (SapCreateUser.Response) SapCallout.action('createUser').params(params/DTO?).call(); 
// or
SapCreateUser.Response response = SapCallout.createUser(params);
SapCreateUser.Response response = SapCallout.deleteUser(userId);
// the problem is that methods are convention, not forced by framework.
```