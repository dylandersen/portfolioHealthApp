/**
 * Test class for Portfolio Health Controller
 */
@isTest
private class PortfolioHealthControllerTest {
  @TestSetup
  static void setupTestData() {
    // Create test accounts
    List<Account> accounts = new List<Account>();
    for (Integer i = 0; i < 5; i++) {
      accounts.add(new Account(Name = 'Test Account ' + i));
    }
    insert accounts;

    // Create test opportunities
    List<Opportunity> opps = new List<Opportunity>();
    for (Integer i = 0; i < 5; i++) {
      opps.add(
        new Opportunity(
          Name = 'Test Opp ' + i,
          AccountId = accounts[i].Id,
          StageName = 'Prospecting',
          CloseDate = Date.today().addDays(30),
          Amount = 100000
        )
      );
    }
    insert opps;

    // Create test cases
    List<Case> cases = new List<Case>();
    for (Integer i = 0; i < 5; i++) {
      cases.add(
        new Case(
          Subject = 'Test Case ' + i,
          AccountId = accounts[i].Id,
          Status = 'New',
          Priority = i < 2 ? 'High' : 'Medium'
        )
      );
    }
    insert cases;
  }

  @isTest
  static void testGetPortfolioOverview() {
    Test.startTest();
    PortfolioOverviewData result = PortfolioHealthController.getPortfolioOverview(
      30
    );
    Test.stopTest();

    System.assertNotEquals(null, result, 'Result should not be null');
    System.assertNotEquals(
      null,
      result.accountHealth,
      'Account health should not be null'
    );
    System.assertNotEquals(
      null,
      result.pipelineHealth,
      'Pipeline health should not be null'
    );
    System.assertNotEquals(
      null,
      result.serviceHealth,
      'Service health should not be null'
    );
    System.assertNotEquals(
      null,
      result.teamHealth,
      'Team health should not be null'
    );
  }

  @isTest
  static void testGetPortfolioOverviewWith60Days() {
    Test.startTest();
    PortfolioOverviewData result = PortfolioHealthController.getPortfolioOverview(
      60
    );
    Test.stopTest();

    System.assertNotEquals(null, result, 'Result should not be null');
  }
}

