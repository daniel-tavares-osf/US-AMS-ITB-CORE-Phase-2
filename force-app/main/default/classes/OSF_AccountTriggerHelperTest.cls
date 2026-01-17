/*************************************************************************************
 * @name         : OSF_AccountTriggerHelperTest
 * @description  : Unit tests that validate the MC Reach evaluation performed by
 *                 OSF_AccountTriggerHelper. Ensures:
 *                   - Correct eligibility evaluation on insert
 *                   - Correct recalculation on update
 *                   - No recalculation when irrelevant fields change
 *
 *                 Uses TestDataFactory to ensure consistent and reusable setup.
 *
 * @autor        : Daniel Tavares
 * @created date : 2025-12-30
 * @modification :
 **************************************************************************************
 * Developer              Date                  Description
 *-------------------------------------------------------------------------------------
 * Daniel Tavares         2025-12-30            Initial creation following AMS standards
 * Daniel Tavares         2026-01-18            Updated to use TestDataFactory
 *************************************************************************************/
@isTest
public with sharing class OSF_AccountTriggerHelperTest {

    /*************************************************************************************
     * INSERT – Valid MC Reach Person Account should produce MC_Reach__pc = true.
     *************************************************************************************/
    @isTest
    static void testMCReachOnInsert() {

        Account acc = TestDataFactory.createValidMCReachPersonAccount();

        Account inserted = [
            SELECT MC_Reach__pc 
            FROM Account 
            WHERE Id = :acc.Id
        ];

        System.assertEquals(
            true,
            inserted.MC_Reach__pc,
            'MC_Reach__pc should be TRUE for a valid Person Account on insert.'
        );
    }

    /*************************************************************************************
     * UPDATE – Changing Rep_Id__pc to blocked value should set MC_Reach__pc = false.
     *************************************************************************************/
    @isTest
    static void testMCReachRecalculationOnUpdate() {

        Account acc = TestDataFactory.createValidMCReachPersonAccount();

        acc.Rep_Id__pc = OSF_Constants.ACCOUNT_REP_ID_BLBXUSER;
        update acc;

        Account updated = [
            SELECT MC_Reach__pc 
            FROM Account 
            WHERE Id = :acc.Id
        ];

        System.assertEquals(
            false,
            updated.MC_Reach__pc,
            'MC_Reach__pc should be FALSE after setting blocked Rep_Id__pc.'
        );
    }

    /*************************************************************************************
     * NO-OP UPDATE – Irrelevant field changes should NOT recalc MC Reach.
     *************************************************************************************/
    @isTest
    static void testNoRecalculationWhenNoRelevantChanges() {

        Account acc = TestDataFactory.createValidMCReachPersonAccount();

        acc.Description = 'This change should not affect MC Reach';
        update acc;

        Account updated = [
            SELECT MC_Reach__pc 
            FROM Account 
            WHERE Id = :acc.Id
        ];

        System.assertEquals(
            true,
            updated.MC_Reach__pc,
            'MC_Reach__pc should remain TRUE when irrelevant fields change.'
        );
    }
}