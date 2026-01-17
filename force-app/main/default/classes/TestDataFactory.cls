/*************************************************************************************
 * @name         : TestDataFactory
 * @description  : Factory class responsible for generating consistent test data across
 *                 the application. Supports creation of:
 *                   - Person Accounts (minimal and MC Reach–valid)
 *                   - Products
 *                   - Standard and Custom Pricebooks
 *                   - Pricebook Entries
 *                   - Orders and OrderItems
 *
 *                 This factory ensures test data consistency, reduces repetition, and
 *                 enforces AMS standards for unit test setup.
 *
 * @author       : Daniel Tavares
 * @created date : 2026-01-18
 * @modification :
 **************************************************************************************
 * Developer              Date                  Description
 *-------------------------------------------------------------------------------------
 * Daniel Tavares         2026-01-18            Initial creation following AMS standards
 *************************************************************************************/
@IsTest
public class TestDataFactory {

    /**********************************************************************************************
     * Creates a minimal Person Account with only required fields.
     **********************************************************************************************/
    public static Account createPersonAccount() {

        Id paRT = Schema.SObjectType.Account.getRecordTypeInfosByName()
                        .get('Person Account')
                        .getRecordTypeId();

        Account pa = new Account(
            RecordTypeId = paRT,
            LastName     = 'PA Test'
        );

        insert pa;
        return pa;
    }

    /**********************************************************************************************
     * Creates a Person Account fully populated for MC Reach evaluation.
     * This method replaces buildValidPersonAccount() in tests.
     **********************************************************************************************/
    public static Account createValidMCReachPersonAccount() {

        Account pa = createPersonAccount();

        pa.Record_Type__pc         = OSF_Constants.ACCOUNT_RECORD_TYPE_RETAIL;
        pa.Customer_Type__pc       = OSF_Constants.ACCOUNT_CUSTOMER_TYPE_CUSTOMER;
        pa.Customer_Status__pc     = 'Active';
        pa.Rep_Id__pc              = 'REP01';
        pa.Days_Last_Demand__pc    = 10;
        pa.Email_Consent__pc       = true;
        pa.Phone_Consent__pc       = false;
        pa.Direct_Mail_Consent__pc = false;

        update pa;
        return pa;
    }

    /**********************************************************************************************
     * PRODUCT + PRICEBOOKS
     **********************************************************************************************/
    public static Map<String, Id> createProductAndPricebooks(Decimal amount){

        Product2 p = new Product2(Name='Test Product', IsActive=true);
        insert p;

        Id stdPbId = Test.getStandardPricebookId();

        PricebookEntry stdPbe = new PricebookEntry(
            Pricebook2Id = stdPbId,
            Product2Id   = p.Id,
            UnitPrice    = amount,
            IsActive     = true
        );
        insert stdPbe;

        Pricebook2 customPb = new Pricebook2(Name='Test PB', IsActive=true);
        insert customPb;

        PricebookEntry customPbe = new PricebookEntry(
            Pricebook2Id = customPb.Id,
            Product2Id   = p.Id,
            UnitPrice    = amount,
            IsActive     = true
        );
        insert customPbe;

        return new Map<String, Id>{
            'product' => p.Id,
            'stdPbe'  => stdPbe.Id,
            'pb'      => customPb.Id,
            'pbEntry' => customPbe.Id
        };
    }

    /**********************************************************************************************
     * ORDER + ORDER ITEM
     **********************************************************************************************/
    public static Order createOrder(Id accId, Date d, Decimal amount){

        Map<String, Id> data = createProductAndPricebooks(amount);

        Order o = new Order(
            AccountId     = accId,
            Status        = 'Draft',
            EffectiveDate = d,
            Pricebook2Id  = data.get('pb')
        );
        insert o;

        OrderItem oi = new OrderItem(
            OrderId         = o.Id,
            PricebookEntryId= data.get('pbEntry'),
            Quantity        = 1,
            UnitPrice       = amount
        );
        insert oi;

        return o;
    }
}