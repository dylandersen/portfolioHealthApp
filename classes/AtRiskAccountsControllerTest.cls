/**
 * Test class for At Risk Accounts Controller
 */
@isTest
private class AtRiskAccountsControllerTest {
  @TestSetup
  static void setupTestData() {
    List<Account> accounts = new List<Account>();
    for (Integer i = 0; i < 3; i++) {
      accounts.add(new Account(Name = 'Test Account ' + i));
    }
    insert accounts;

    List<Case> cases = new List<Case>();
    for (Integer i = 0; i < 3; i++) {
      for (Integer j = 0; j < 5; j++) {
        cases.add(
          new Case(
            Subject = 'Test Case',
            AccountId = accounts[i].Id,
            Status = 'New',
            Priority = 'High'
          )
        );
      }
    }
    insert cases;
  }

  @isTest
  static void testGetAtRiskAccounts() {
    Test.startTest();
    List<AtRiskAccountData> result = AtRiskAccountsController.getAtRiskAccounts();
    Test.stopTest();

    System.assertNotEquals(null, result, 'Result should not be null');
  }
}

