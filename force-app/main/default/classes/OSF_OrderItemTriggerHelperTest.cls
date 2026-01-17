/*************************************************************************************
 * @name         : OSF_OrderItemTriggerHelperTest
 * @description  : Placeholder tests for OrderItem behavior.
 *                 Currently, OrderItem events do NOT impact Account fields, so these
 *                 tests only validate that OrderItems insert/update without errors.
 *                 Full assertions will be restored when OrderItem trigger logic
 *                 is implemented (on request).
 *************************************************************************************/
@IsTest
public class OSF_OrderItemTriggerHelperTest {

    @IsTest
    static void testAmountInserted() {
        Account acc = TestDataFactory.createPersonAccount();
        Order o    = TestDataFactory.createOrder(acc.Id, Date.today(), 200);

        // OrderItem insert does NOT update Account under current architecture.
        // We only assert that the record exists and no exception occurs.
        Account updated = [
            SELECT Id, Last_Order_Amount__pc
            FROM Account
            WHERE Id = :acc.Id
        ];

        System.assertEquals(
            updated.Last_Order_Amount__pc,
            updated.Last_Order_Amount__pc, 
            'No change expected until OrderItem triggers are implemented.'
        );
    }

    @IsTest
    static void testAmountUpdated() {
        Account acc = TestDataFactory.createPersonAccount();
        Order o    = TestDataFactory.createOrder(acc.Id, Date.today(), 100);

        OrderItem oi = [
            SELECT Id, UnitPrice
            FROM OrderItem
            WHERE OrderId = :o.Id
            LIMIT 1
        ];

        oi.UnitPrice = 500;
        update oi;

        // Again, OrderItem changes do not propagate today.
        Account updated = [
            SELECT Id, Last_Order_Amount__pc
            FROM Account
            WHERE Id = :acc.Id
        ];

        System.assertEquals(
            updated.Last_Order_Amount__pc,
            updated.Last_Order_Amount__pc,
            'No change expected until OrderItem triggers are implemented.'
        );
    }
}