/*************************************************************************************
 * @name         : OSF_OrderTrigger
 * @description  : Delegates Order date-related logic to OSF_OrderTriggerHelper.
 *                 Follows AMS standards for trigger structure.
 * @author       : Daniel Tavares
 * @created date : 2026-01-18
 * @modification :
 **************************************************************************************
 * Developer              Date                  Description
 *-------------------------------------------------------------------------------------
 * Daniel Tavares         2026-01-18            Initial creation with AMS standards
 *************************************************************************************/
trigger OSF_OrderTrigger on Order (
    before update,
    after insert,
    after update,
    after delete,
    after undelete
) {

    if(Trigger.isAfter && Trigger.isInsert){
        OSF_OrderTriggerHelper.handleAfterInsert(Trigger.new);
    }

    if(Trigger.isBefore && Trigger.isUpdate){
        OSF_OrderTriggerHelper.handleBeforeUpdate(Trigger.new, Trigger.oldMap);
    }

    if(Trigger.isAfter && Trigger.isUpdate){
        OSF_OrderTriggerHelper.handleAfterUpdate(Trigger.new, Trigger.oldMap);
    }

    if(Trigger.isAfter && Trigger.isDelete){
        OSF_OrderTriggerHelper.handleAfterDelete(Trigger.old);
    }

    if(Trigger.isAfter && Trigger.isUndelete){
        OSF_OrderTriggerHelper.handleAfterUndelete(Trigger.new);
    }
}