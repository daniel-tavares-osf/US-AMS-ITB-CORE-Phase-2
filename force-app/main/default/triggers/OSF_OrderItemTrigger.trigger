/*************************************************************************************
 * @name         : OSF_OrderItemTrigger
 * @description  : Delegates Order amount recalculation to OSF_OrderItemTriggerHelper.
 *                 Must run AFTER OrderItems to update Order TotalAmount-dependent
 *                 logic such as Last Order Amount on Account (Person Account fields).
 *                 Follows AMS trigger best practices.
 *************************************************************************************/
trigger OSF_OrderItemTrigger on OrderItem (
    after insert,
    after update,
    after delete,
    after undelete
) {

    if(Trigger.isAfter && Trigger.isInsert){
        OSF_OrderItemTriggerHelper.handleAfterChange(Trigger.new);
    }

    if(Trigger.isAfter && Trigger.isUpdate){
        OSF_OrderItemTriggerHelper.handleAfterChange(Trigger.new);
    }

    if(Trigger.isAfter && Trigger.isDelete){
        OSF_OrderItemTriggerHelper.handleAfterChange(Trigger.old);
    }

    if(Trigger.isAfter && Trigger.isUndelete){
        OSF_OrderItemTriggerHelper.handleAfterChange(Trigger.new);
    }
}