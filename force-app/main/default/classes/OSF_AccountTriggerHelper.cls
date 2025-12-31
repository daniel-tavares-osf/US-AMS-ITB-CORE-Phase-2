/*************************************************************************************
 * @name         : OSF_AccountTriggerHelper
 * @description  : Trigger helper responsible for evaluating Contact-proxy fields 
 *                 stored on the Account object (fields ending in __pc) and applying 
 *                 MC Reach eligibility rules based on those values.
 *                 
 *                 This helper centralizes all logic executed during before-insert 
 *                 and before-update operations of the Account trigger. Only records 
 *                 with meaningful changes to Contact-derived fields are re-evaluated.
 *                 
 * @author       : Daniel Tavares
 * @created date : 2025-12-30
 * @modification :
 **************************************************************************************
 * Developer              Date                  Description
 *-------------------------------------------------------------------------------------
 * Daniel Tavares         2025-12-30            Initial creation following AMS standards
 *************************************************************************************/
public with sharing class OSF_AccountTriggerHelper {

    // ============================================================================================
    // Entry Point
    // ============================================================================================

    /**********************************************************************************************
    * @description    Main entry point executed by the Account trigger during BEFORE INSERT and 
    *                 BEFORE UPDATE events.
    *                 
    *                 This method:
    *                   1. Identifies which Account records had meaningful changes to the fields
    *                      that mirror Contact data (fields ending in __pc).
    *                   2. Recalculates MC_Reach__pc only for changed records.
    *                 
    * @param          newList - The current versions of the Account records (Trigger.new).
    * @param          oldMap  - Previous Account values (Trigger.oldMap). Null on insert.
    **********************************************************************************************/
    public static void beforeInsertUpdate(List<Account> newList, Map<Id, Account> oldMap) {
        Map<Id, Account> changedRecords = detectChanges(newList, oldMap);
        applyMCReach(changedRecords);
    }


    // ============================================================================================
    // Change Detection
    // ============================================================================================

    /**********************************************************************************************
    * @description    Compares Contact-proxy fields (__pc) on Account to determine whether any 
    *                 relevant value changed. Only changed records require recalculation of 
    *                 MC_Reach__pc.
    *                 
    *                 Fields evaluated:
    *                   - Record_Type__pc
    *                   - Customer_Type__pc
    *                   - Customer_Status__pc
    *                   - Rep_Id__pc
    *                   - Days_Last_Demand__pc
    *                   - Email_Consent__pc
    *                   - Phone_Consent__pc
    *                   - Direct_Mail_Consent__pc
    *
    * @param          newList - New record images.
    * @param          oldMap  - Old record images (null on insert).
    * @return         Map<Id, Account> containing only records that must be recalculated.
    **********************************************************************************************/
    private static Map<Id, Account> detectChanges(
        List<Account> newList,
        Map<Id, Account> oldMap
    ) {
        Map<Id, Account> results = new Map<Id, Account>();

        for (Account acc : newList) {

            // Insert always recalculates
            if (oldMap == null || !oldMap.containsKey(acc.Id)) {
                results.put(acc.Id, acc);
                continue;
            }

            Account oldAcc = oldMap.get(acc.Id);

            Boolean wasModified =
                   acc.Record_Type__pc         != oldAcc.Record_Type__pc
                || acc.Customer_Type__pc       != oldAcc.Customer_Type__pc
                || acc.Customer_Status__pc     != oldAcc.Customer_Status__pc
                || acc.Rep_Id__pc              != oldAcc.Rep_Id__pc
                || acc.Days_Last_Demand__pc    != oldAcc.Days_Last_Demand__pc
                || acc.Email_Consent__pc       != oldAcc.Email_Consent__pc
                || acc.Phone_Consent__pc       != oldAcc.Phone_Consent__pc
                || acc.Direct_Mail_Consent__pc != oldAcc.Direct_Mail_Consent__pc;

            if (wasModified) {
                results.put(acc.Id, acc);
            }
        }

        return results;
    }


    // ============================================================================================
    // MC Reach Calculation
    // ============================================================================================

    /**********************************************************************************************
    * @description    Applies MC Reach business rules to determine whether an Account qualifies 
    *                 based on Contact-derived (_pc) data.
    *
    *                 The following criteria must ALL be true:
    *                   - Record_Type__pc matches allowed Retail type
    *                   - Customer_Type__pc is in the allowed set
    *                   - Customer_Status__pc is NOT in the blocked list
    *                   - Rep_Id__pc is NOT blocked
    *                   - Days_Last_Demand__pc is within defined boundaries
    *                   - At least one consent flag (__pc) is true
    *                 
    *                 The final value is stored in:
    *                   - MC_Reach__pc
    *
    * @param          accMap - Map of Account records requiring eligibility evaluation.
    **********************************************************************************************/
    private static void applyMCReach(Map<Id, Account> accMap) {
        if (accMap.isEmpty()) return;

        for (Account acc : accMap.values()) {

            Boolean meetsRecordType =
                acc.Record_Type__pc == OSF_Constants.ACCOUNT_RECORD_TYPE_RETAIL;

            Boolean meetsCustomerType =
                   acc.Customer_Type__pc == OSF_Constants.ACCOUNT_CUSTOMER_TYPE_CUSTOMER
                || acc.Customer_Type__pc == OSF_Constants.ACCOUNT_CUSTOMER_TYPE_SEED_NAME
                || acc.Customer_Type__pc == OSF_Constants.ACCOUNT_CUSTOMER_TYPE_TEST;

            Boolean meetsStatus =
                   acc.Customer_Status__pc != OSF_Constants.ACCOUNT_STATUS_DECEASED
                && acc.Customer_Status__pc != OSF_Constants.ACCOUNT_STATUS_INACTIVE_EBAY
                && acc.Customer_Status__pc != OSF_Constants.ACCOUNT_STATUS_TERMINATED;

            Boolean meetsRep =
                acc.Rep_Id__pc != OSF_Constants.ACCOUNT_REP_ID_BLBXUSER;

            Boolean meetsDays =
                acc.Days_Last_Demand__pc >= OSF_Constants.ACCOUNT_DAYS_MIN &&
                acc.Days_Last_Demand__pc <= OSF_Constants.ACCOUNT_DAYS_MAX;

            Boolean meetsConsent =
                   acc.Email_Consent__pc
                || acc.Phone_Consent__pc
                || acc.Direct_Mail_Consent__pc;

            acc.MC_Reach__pc =
                meetsRecordType &&
                meetsCustomerType &&
                meetsStatus &&
                meetsRep &&
                meetsDays &&
                meetsConsent;
        }
    }
}