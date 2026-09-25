public with sharing class SapCallout extends Callout implements Callout.Callable {
   public SapCallout request() {
       return new SapCallout();
   }

   private SapCallout() {
    
   }
}