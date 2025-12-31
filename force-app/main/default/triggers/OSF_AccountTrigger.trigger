/*************************************************************************************
 * @name         : OSF_AccountTrigger
 * @description  : Delegates logic to OSF_AccountTriggerHelper. No business logic here.
 *                 Follows OSF and AMS best practices for trigger design.
 * @author       : Daniel Tavares
 * @created date : 2025-12-30
 * @modification :
 **************************************************************************************
 * Developer              Date                  Description
 *-------------------------------------------------------------------------------------
 * Daniel Tavares         2025-12-30            Initial creation following AMS standards
 *************************************************************************************/
trigger OSF_AccountTrigger on Account (before insert, before update) {

    if (Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)) {
        OSF_AccountTriggerHelper.beforeInsertUpdate(
            Trigger.new,
            Trigger.isUpdate ? Trigger.oldMap : null
        );
    }
}