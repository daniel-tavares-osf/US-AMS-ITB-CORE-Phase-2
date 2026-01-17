/*************************************************************************************
 * @name         : OSF_OrderTriggerHelper
 * @description  : Handles Order date-based logic for Last Order Date on Account.
 *                 Uses EffectiveDate as source of truth for Order Date.
 *                 Only runs in AFTER events (INSERT/UPDATE/UNDELETE).
 *                 Fully bulkified and AMS compliant.
 *************************************************************************************/
public class OSF_OrderTriggerHelper {

    public static void handleBeforeUpdate(List<Order> newList, Map<Id, Order> oldMap){
        // reserved for future validations
    }

    public static void handleAfterInsert(List<Order> newOrders){
        updateAccountDate(newOrders);
    }

    public static void handleAfterUpdate(List<Order> newOrders, Map<Id, Order> oldMap){
        updateAccountDate(newOrders);
    }

    public static void handleAfterDelete(List<Order> oldOrders){
        recalcAfterDeleteOrUndelete(oldOrders);
    }

    public static void handleAfterUndelete(List<Order> newOrders){
        updateAccountDate(newOrders);
    }


    /************ DATE UPDATE LOGIC ************/
    private static void updateAccountDate(List<Order> orders){

        Set<Id> accountIds = new Set<Id>();
        for(Order o : orders){
            if(o.AccountId != null) accountIds.add(o.AccountId);
        }
        if(accountIds.isEmpty()) return;

        Map<Id, Account> accMap =
            new Map<Id, Account>([
                SELECT Id, Last_Order_Date__pc
                FROM Account
                WHERE Id IN :accountIds
            ]);

        List<Account> updates = new List<Account>();

        for(Order o : orders){
            if(o.AccountId == null) continue;

            Account acc = accMap.get(o.AccountId);
            if(acc == null) continue;

            Date orderDate = o.EffectiveDate;
            if(orderDate == null) continue;

            if(acc.Last_Order_Date__pc == null || orderDate > acc.Last_Order_Date__pc){
                updates.add(new Account(
                    Id = acc.Id,
                    Last_Order_Date__pc = orderDate
                ));
            }
        }

        if(!updates.isEmpty()) update updates;
    }


    /************ RECALC LOGIC FOR DELETE/UNDELETE ************/
    private static void recalcAfterDeleteOrUndelete(List<Order> orders){

        Set<Id> accountIds = new Set<Id>();
        for(Order o : orders){
            if(o.AccountId != null) accountIds.add(o.AccountId);
        }
        if(accountIds.isEmpty()) return;

        List<Account> updates = new List<Account>();

        for(Id accId : accountIds){

            AggregateResult ar = [
                SELECT MAX(EffectiveDate) maxDate
                FROM Order
                WHERE AccountId = :accId
            ];

            Date maxDate = (Date)ar.get('maxDate');

            if(maxDate == null){
                updates.add(new Account(
                    Id = accId,
                    Last_Order_Date__pc = null
                ));
                continue;
            }

            updates.add(new Account(
                Id = accId,
                Last_Order_Date__pc = maxDate
            ));
        }

        if(!updates.isEmpty()) update updates;
    }
}