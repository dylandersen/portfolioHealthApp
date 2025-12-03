/**
 * Test class for Pipeline Dashboard Controller
 */
@isTest
private class PipelineDashboardControllerTest {
  @TestSetup
  static void setupTestData() {
    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;

    List<Opportunity> opps = new List<Opportunity>();
    for (Integer i = 0; i < 5; i++) {
      opps.add(
        new Opportunity(
          Name = 'Test Opp ' + i,
          AccountId = testAccount.Id,
          StageName = 'Prospecting',
          CloseDate = Date.today().addDays(30),
          Amount = 50000
        )
      );
    }
    insert opps;
  }

  @isTest
  static void testGetPipelineDeals() {
    Test.startTest();
    List<PipelineDealData> result = PipelineDashboardController.getPipelineDeals(
      'All',
      'All'
    );
    Test.stopTest();

    System.assertNotEquals(null, result, 'Result should not be null');
    System.assert(result.size() > 0, 'Should return deals');
  }

  @isTest
  static void testGetStageOptions() {
    Test.startTest();
    List<String> result = PipelineDashboardController.getStageOptions();
    Test.stopTest();

    System.assertNotEquals(null, result, 'Result should not be null');
    System.assert(result.size() > 0, 'Should return stage options');
  }
}

