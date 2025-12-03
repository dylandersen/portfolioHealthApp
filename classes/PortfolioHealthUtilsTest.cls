/**
 * Test class for Portfolio Health Utils
 */
@isTest
private class PortfolioHealthUtilsTest {
  @isTest
  static void testCalculateAverageScore() {
    List<Decimal> scores = new List<Decimal>{ 80, 90, 70 };
    Decimal result = PortfolioHealthUtils.calculateAverageScore(scores);
    System.assertEquals(80, result, 'Average should be 80');
  }

  @isTest
  static void testGetHealthStatus() {
    System.assertEquals(
      'Excellent',
      PortfolioHealthUtils.getHealthStatus(85),
      'Score 85 should be Excellent'
    );
    System.assertEquals(
      'Good',
      PortfolioHealthUtils.getHealthStatus(65),
      'Score 65 should be Good'
    );
    System.assertEquals(
      'Moderate',
      PortfolioHealthUtils.getHealthStatus(45),
      'Score 45 should be Moderate'
    );
    System.assertEquals(
      'At Risk',
      PortfolioHealthUtils.getHealthStatus(25),
      'Score 25 should be At Risk'
    );
    System.assertEquals(
      'Critical',
      PortfolioHealthUtils.getHealthStatus(10),
      'Score 10 should be Critical'
    );
  }

  @isTest
  static void testFormatCurrency() {
    System.assertEquals(
      '$1.0M',
      PortfolioHealthUtils.formatCurrency(1000000),
      'Should format millions'
    );
    System.assertEquals(
      '$5.5K',
      PortfolioHealthUtils.formatCurrency(5500),
      'Should format thousands'
    );
    System.assertEquals(
      '$100',
      PortfolioHealthUtils.formatCurrency(100),
      'Should format hundreds'
    );
  }

  @isTest
  static void testGetDateRangeFilter() {
    Date result = PortfolioHealthUtils.getDateRangeFilter(30);
    System.assertEquals(
      Date.today().addDays(-30),
      result,
      'Should return date 30 days ago'
    );
  }

  @isTest
  static void testCalculateTrend() {
    System.assertEquals(
      'Improving',
      PortfolioHealthUtils.calculateTrend(80, 70),
      'Should detect improving trend'
    );
    System.assertEquals(
      'Declining',
      PortfolioHealthUtils.calculateTrend(60, 75),
      'Should detect declining trend'
    );
    System.assertEquals(
      'Stable',
      PortfolioHealthUtils.calculateTrend(70, 72),
      'Should detect stable trend'
    );
  }
}

