public abstract without sharing class Callout implements Callable {
    public interface Request {
        Callout request();
    }

    public interface Callable {

    }
}