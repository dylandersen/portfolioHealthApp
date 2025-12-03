/**
 * Utility class for Portfolio Health calculations and shared logic
 */
public with sharing class PortfolioHealthUtils {
  /**
   * Calculate simple average of health scores
   */
  public static Decimal calculateAverageScore(List<Decimal> scores) {
    if (scores == null || scores.isEmpty()) {
      return 0;
    }

    Decimal total = 0;
    Integer count = 0;

    for (Decimal score : scores) {
      if (score != null) {
        total += score;
        count++;
      }
    }

    return count > 0 ? (total / count) : 0;
  }

  /**
   * Map numerical score to health status
   */
  public static String getHealthStatus(Decimal score) {
    if (score >= 80) {
      return 'Excellent';
    } else if (score >= 60) {
      return 'Good';
    } else if (score >= 40) {
      return 'Moderate';
    } else if (score >= 20) {
      return 'At Risk';
    }
    return 'Critical';
  }

  /**
   * Format currency with K/M notation
   */
  public static String formatCurrency(Decimal amount) {
    if (amount == null || amount == 0) {
      return '$0';
    }
    if (amount >= 1000000) {
      return '$' + String.valueOf((amount / 1000000).setScale(1)) + 'M';
    } else if (amount >= 1000) {
      return '$' + String.valueOf((amount / 1000).setScale(1)) + 'K';
    }
    return '$' + String.valueOf(amount.setScale(0));
  }

  /**
   * Get date filter for SOQL based on day range
   */
  public static Date getDateRangeFilter(Integer days) {
    return Date.today().addDays(-days);
  }

  /**
   * Calculate trend from current vs previous period scores
   */
  public static String calculateTrend(
    Decimal currentScore,
    Decimal previousScore
  ) {
    if (previousScore == null || previousScore == 0) {
      return 'Stable';
    }

    Decimal diff = currentScore - previousScore;
    if (diff > 5) {
      return 'Improving';
    } else if (diff < -5) {
      return 'Declining';
    }
    return 'Stable';
  }
}

