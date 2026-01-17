/*************************************************************************************
 * @name         : OSF_OrderTriggerHelperTest
 * @description  : Tests Order date logic (Last_Order_Date__pc).
 *************************************************************************************/
@IsTest
public class OSF_OrderTriggerHelperTest {

    @IsTest
    static void testInsert(){
        Account acc = TestDataFactory.createPersonAccount();
        Order o = TestDataFactory.createOrder(acc.Id, Date.today(), 100);

        Account updated = [
            SELECT Last_Order_Date__pc
            FROM Account
            WHERE Id = :acc.Id
        ];

        System.assertEquals(Date.today(), updated.Last_Order_Date__pc);
    }

    @IsTest
    static void testUpdate(){
        Account acc = TestDataFactory.createPersonAccount();
        Order o = TestDataFactory.createOrder(acc.Id, Date.today().addDays(-5), 100);

        o.EffectiveDate = Date.today();
        update o;

        Account updated = [
            SELECT Last_Order_Date__pc
            FROM Account
            WHERE Id = :acc.Id
        ];

        System.assertEquals(Date.today(), updated.Last_Order_Date__pc);
    }

    @IsTest
    static void testDelete(){
        Account acc = TestDataFactory.createPersonAccount();

        Order o1 = TestDataFactory.createOrder(acc.Id, Date.today().addDays(-3), 10);
        Order o2 = TestDataFactory.createOrder(acc.Id, Date.today(), 20);

        delete o2;

        Account updated = [
            SELECT Last_Order_Date__pc
            FROM Account
            WHERE Id = :acc.Id
        ];

        System.assertEquals(o1.EffectiveDate, updated.Last_Order_Date__pc);
    }

    @IsTest
    static void testUndelete(){
        Account acc = TestDataFactory.createPersonAccount();

        Order o1 = TestDataFactory.createOrder(acc.Id, Date.today().addDays(-1), 10);
        Order o2 = TestDataFactory.createOrder(acc.Id, Date.today(), 20);

        delete o2;
        undelete o2;

        Account updated = [
            SELECT Last_Order_Date__pc
            FROM Account
            WHERE Id = :acc.Id
        ];

        System.assertEquals(o2.EffectiveDate, updated.Last_Order_Date__pc);
    }
}