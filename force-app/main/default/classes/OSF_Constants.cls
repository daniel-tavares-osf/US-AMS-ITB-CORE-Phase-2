/*************************************************************************************
 * @name         : OSF_Constants
 * @description  : Centralized constant values used across multiple Apex classes.
 *                 Ensures consistency and maintainability across the org.
 * @author       : Daniel Tavares
 * @created date : 2025-12-30
 **************************************************************************************
 * Developer              Date                  Description
 *-------------------------------------------------------------------------------------
 * Daniel Tavares         2025-12-30            Initial creation following AMS standards
 *************************************************************************************/
public with sharing class OSF_Constants {

    /**********************************************************************************************
    * @description Account Record Types
    **********************************************************************************************/
    public static final String ACCOUNT_RECORD_TYPE_RETAIL = 'Retail';

    /**********************************************************************************************
    * @description Account Customer Types
    **********************************************************************************************/
    public static final String ACCOUNT_CUSTOMER_TYPE_CUSTOMER  = 'Customer';
    public static final String ACCOUNT_CUSTOMER_TYPE_SEED_NAME = 'Seed Name';
    public static final String ACCOUNT_CUSTOMER_TYPE_TEST      = 'Test';

    /**********************************************************************************************
    * @description Account Status values that block MC Reach
    **********************************************************************************************/
    public static final String ACCOUNT_STATUS_DECEASED      = 'Deceased';
    public static final String ACCOUNT_STATUS_INACTIVE_EBAY = 'Inactive - eBay';
    public static final String ACCOUNT_STATUS_TERMINATED    = 'Terminated';

    /**********************************************************************************************
    * @description Rep Id values that block MC Reach
    **********************************************************************************************/
    public static final String ACCOUNT_REP_ID_BLBXUSER = 'BLBXUSER';

    /**********************************************************************************************
    * @description Days_Last_Demand__c boundaries
    **********************************************************************************************/
    public static final Integer ACCOUNT_DAYS_MIN = 0;
    public static final Integer ACCOUNT_DAYS_MAX = 730;
}