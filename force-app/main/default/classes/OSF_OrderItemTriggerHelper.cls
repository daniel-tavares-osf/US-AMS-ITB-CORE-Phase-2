/*************************************************************************************
 * @name         : OSF_OrderItemTriggerHelper
 * @description  : Handles Order amount-based logic for Last Order Amount on Account.
 *                 Runs after OrderItem DML, ensuring Order.TotalAmount is correct.
 *                 Uses Person Account fields Last_Order_Amount__pc.
 *                 Fully bulkified and AMS compliant.
 *************************************************************************************/
public class OSF_OrderItemTriggerHelper {

    public static void handleAfterChange(List<OrderItem> items){

        Set<Id> orderIds = new Set<Id>();
        for(OrderItem oi : items){
            if(oi.OrderId != null) orderIds.add(oi.OrderId);
        }
        if(orderIds.isEmpty()) return;

        Map<Id, Order> orderMap = new Map<Id, Order>(
            [SELECT Id, AccountId, EffectiveDate, TotalAmount
             FROM Order
             WHERE Id IN :orderIds]
        );

        Set<Id> accountIds = new Set<Id>();
        for(Order o : orderMap.values()){
            if(o.AccountId != null) accountIds.add(o.AccountId);
        }

        if(accountIds.isEmpty()) return;

        Map<Id, Account> accMap = new Map<Id, Account>(
            [SELECT Id, Last_Order_Date__pc, Last_Order_Amount__pc
             FROM Account
             WHERE Id IN :accountIds]
        );

        List<Account> updates = new List<Account>();

        for(Order o : orderMap.values()){

            Account acc = accMap.get(o.AccountId);
            if(acc == null) continue;
            if(o.EffectiveDate == null) continue;

            Boolean isMostRecent =
                acc.Last_Order_Date__pc == null ||
                o.EffectiveDate >= acc.Last_Order_Date__pc;

            if(isMostRecent){
                updates.add(new Account(
                    Id = acc.Id,
                    Last_Order_Amount__pc = o.TotalAmount
                ));
            }
        }

        if(!updates.isEmpty()) update updates;
    }
}