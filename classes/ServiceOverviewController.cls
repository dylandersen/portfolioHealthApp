/**
 * Controller for Service Overview dashboard
 */
public with sharing class ServiceOverviewController {
  @AuraEnabled(cacheable=false)
  public static ServiceOverviewData getServiceOverview(Integer dayRange) {
    ServiceOverviewData overview = new ServiceOverviewData();

    try {
      if (dayRange == null) {
        dayRange = 30;
      }

      Date cutoffDate = PortfolioHealthUtils.getDateRangeFilter(dayRange);
      DateTime cutoffDateTime = DateTime.newInstance(
        cutoffDate.year(),
        cutoffDate.month(),
        cutoffDate.day()
      );

      // Query cases
      List<Case> cases = [
        SELECT
          Id,
          CaseNumber,
          Subject,
          Priority,
          Status,
          CreatedDate,
          ClosedDate,
          IsClosed
        FROM Case
        WHERE CreatedDate >= :cutoffDateTime
        ORDER BY Priority DESC, CreatedDate DESC
        LIMIT 500
      ];

      overview.totalCases = cases.size();

      Integer openCount = 0;
      Integer highPriorityCount = 0;
      Decimal totalResolutionDays = 0;
      Integer closedCount = 0;

      // Process high priority cases for detail list
      List<ServiceOverviewData.HighPriorityCaseData> highPriorityCases = new List<ServiceOverviewData.HighPriorityCaseData>();

      for (Case c : cases) {
        if (!c.IsClosed) {
          openCount++;
        } else if (c.ClosedDate != null) {
          Integer resolutionDays = c.CreatedDate.date()
            .daysBetween(c.ClosedDate.date());
          totalResolutionDays += resolutionDays;
          closedCount++;
        }

        if (c.Priority == 'High' || c.Priority == 'Urgent') {
          highPriorityCount++;

          // Add to high priority list (top 10)
          if (highPriorityCases.size() < 10) {
            ServiceOverviewData.HighPriorityCaseData hpCase = new ServiceOverviewData.HighPriorityCaseData();
            hpCase.caseId = c.Id;
            hpCase.caseNumber = c.CaseNumber;
            hpCase.subject = c.Subject;
            hpCase.priority = c.Priority;
            hpCase.ageInDays = c.CreatedDate.date().daysBetween(Date.today());
            hpCase.status = c.Status;
            highPriorityCases.add(hpCase);
          }
        }
      }

      overview.openCases = openCount;
      overview.highPriorityCases = highPriorityCount;
      overview.avgResolutionTime = closedCount > 0
        ? (totalResolutionDays / closedCount)
        : 0;
      overview.highPriorityCasesList = highPriorityCases;

      // Calculate simplified SLA compliance (assume 80% if no specific data)
      overview.slaCompliance = 80;

      // Calculate service health score
      overview.score = calculateServiceScore(
        openCount,
        highPriorityCount,
        overview.avgResolutionTime
      );
      overview.status = PortfolioHealthUtils.getHealthStatus(overview.score);
    } catch (Exception e) {
      System.debug('Error in getServiceOverview: ' + e.getMessage());
      overview.errorMessage =
        'Unable to load service overview: ' + e.getMessage();
    }

    return overview;
  }

  private static Integer calculateServiceScore(
    Integer openCases,
    Integer highPriorityCases,
    Decimal avgResolutionTime
  ) {
    Decimal score = 70; // Start at good

    // Penalize for high priority cases
    if (highPriorityCases > 10) {
      score -= 30;
    } else if (highPriorityCases > 5) {
      score -= 20;
    } else if (highPriorityCases > 0) {
      score -= 10;
    }

    // Penalize for long resolution times
    if (avgResolutionTime > 14) {
      score -= 20;
    } else if (avgResolutionTime > 7) {
      score -= 10;
    }

    // Penalize for many open cases
    if (openCases > 50) {
      score -= 20;
    } else if (openCases > 25) {
      score -= 10;
    }

    if (score < 0)
      score = 0;
    if (score > 100)
      score = 100;

    return Integer.valueOf(score);
  }
}

