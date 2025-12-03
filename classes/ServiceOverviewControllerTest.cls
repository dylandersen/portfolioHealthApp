/**
 * Test class for Service Overview Controller
 */
@isTest
private class ServiceOverviewControllerTest {
  @TestSetup
  static void setupTestData() {
    List<Case> cases = new List<Case>();
    for (Integer i = 0; i < 10; i++) {
      cases.add(
        new Case(
          Subject = 'Test Case ' + i,
          Status = 'New',
          Priority = i < 3 ? 'High' : 'Medium'
        )
      );
    }
    insert cases;
  }

  @isTest
  static void testGetServiceOverview() {
    Test.startTest();
    ServiceOverviewData result = ServiceOverviewController.getServiceOverview(
      30
    );
    Test.stopTest();

    System.assertNotEquals(null, result, 'Result should not be null');
    System.assert(result.totalCases > 0, 'Should have cases');
  }
}

