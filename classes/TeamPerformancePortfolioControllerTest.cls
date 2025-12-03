/**
 * Test class for Team Performance Portfolio Controller
 */
@isTest
private class TeamPerformancePortfolioControllerTest {
  @TestSetup
  static void setupTestData() {
    // Test data is created with test users automatically
  }

  @isTest
  static void testGetTeamPerformance() {
    Test.startTest();
    List<TeamRepData> result = TeamPerformancePortfolioController.getTeamPerformance(
      30
    );
    Test.stopTest();

    System.assertNotEquals(null, result, 'Result should not be null');
  }
}

