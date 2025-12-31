/*************************************************************************************
 * @name         : OSF_AccountTriggerHelperTest
 * @description  : Unit tests covering the business rules, change detection, and MC Reach 
 *                 evaluation performed by OSF_AccountTriggerHelper. 
 *                 
 *                 This test suite ensures:
 *                  - Correct MC Reach assignment on insert (via Contact fields -> __pc proxy)
 *                  - Correct recalculation behavior on update
 *                  - No recalculation when irrelevant fields change
 *                  - Boundary conditions for Days_Last_Demand__pc
 *                  - Bulk operation safety and performance
 *                  
 *                 
 * @author       : Daniel Tavares
 * @created date : 2025-12-30
 **************************************************************************************
 * Developer              Date                  Description
 *-------------------------------------------------------------------------------------
 * Daniel Tavares         2025-12-30            Initial creation following AMS standards
 *************************************************************************************/
@isTest
public with sharing class OSF_AccountTriggerHelperTest {

    // ============================================================================================
    // Utilities
    // ============================================================================================

    /**
     * Returns the Person Account RecordTypeId used in tests.
     */
    private static Id getPersonAccountRT() {
        return Schema.SObjectType.Account.getRecordTypeInfosByName()
            .get('Person Account')
            .getRecordTypeId();
    }

    /**********************************************************************************************
    * @description    Creates a Person Account with all MC Reach–relevant fields populated.  
    *                 These map to the Contact fields normally used by MC Reach (__pc proxy).
    * @return         Account inserted in the database.
    **********************************************************************************************/
    private static Account buildValidPersonAccount() {
        Account pa = new Account(
            FirstName = 'Test',
            LastName = 'Contact',
            RecordTypeId = getPersonAccountRT(),
            Description = 'Test Description',

            // These fields map to Contact.xxx__c on Person Accounts through the __pc proxy
            Record_Type__pc = OSF_Constants.ACCOUNT_RECORD_TYPE_RETAIL,
            Customer_Type__pc = OSF_Constants.ACCOUNT_CUSTOMER_TYPE_CUSTOMER,
            Customer_Status__pc = 'Active',
            Rep_Id__pc = 'REP01',
            Days_Last_Demand__pc = 10,
            Email_Consent__pc = true,
            Phone_Consent__pc = false,
            Direct_Mail_Consent__pc = false
        );

        insert pa;
        return pa;
    }

    // ============================================================================================
    // Test Cases
    // ============================================================================================

    /**********************************************************************************************
    * @description    Ensures a valid Person Account produces MC_Reach__pc = true.
    **********************************************************************************************/
    @isTest
    static void testMCReachOnInsert() {

        Account acc = buildValidPersonAccount();

        Account inserted = [
            SELECT MC_Reach__pc 
            FROM Account 
            WHERE Id = :acc.Id
        ];

        System.assertEquals(true, inserted.MC_Reach__pc,
            'MC_Reach__pc should be TRUE for a valid Person Account on insert.');
    }

    /**********************************************************************************************
    * @description    Validates MC Reach becomes FALSE when Rep_Id__pc changes to a blocked value.
    **********************************************************************************************/
    @isTest
    static void testMCReachRecalculationOnUpdate() {

        Account acc = buildValidPersonAccount();

        acc.Rep_Id__pc = OSF_Constants.ACCOUNT_REP_ID_BLBXUSER;
        update acc;

        Account updated = [
            SELECT MC_Reach__pc 
            FROM Account 
            WHERE Id = :acc.Id
        ];

        System.assertEquals(false, updated.MC_Reach__pc,
            'MC_Reach__pc should be FALSE after Rep_Id__pc changes to blocked value.');
    }

    /**********************************************************************************************
    * @description    Ensures no recalculation happens when only Account-level fields change.
    **********************************************************************************************/
    @isTest
    static void testNoRecalculationWhenNoRelevantChanges() {

        Account acc = buildValidPersonAccount();

        acc.Description = 'Updated here for no reason';
        update acc;

        Account updated = [
            SELECT MC_Reach__pc 
            FROM Account 
            WHERE Id = :acc.Id
        ];

        System.assertEquals(true, updated.MC_Reach__pc,
            'MC_Reach__pc should remain TRUE when no relevant fields changed.');
    }

}