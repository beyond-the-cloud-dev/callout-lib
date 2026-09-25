public abstract without sharing class Callout implements Callable {
    public interface Request {
        Callable request();
    }

    public interface Callable {

    }

    protected Callout(String externalCredential) {

    }
}