/**
 * Controller for Portfolio Overview dashboard
 * Aggregates health data from accounts, opportunities, cases, and team performance
 */
public with sharing class PortfolioHealthController {
  /**
   * Get complete portfolio overview with aggregate health scores
   * @param dayRange Number of days to look back (30, 60, or 90)
   * @return Portfolio overview data with all health metrics
   */
  @AuraEnabled(cacheable=false)
  public static PortfolioOverviewData getPortfolioOverview(Integer dayRange) {
    PortfolioOverviewData overview = new PortfolioOverviewData();

    try {
      // Default to 30 days if not specified
      if (dayRange == null) {
        dayRange = 30;
      }

      Date cutoffDate = PortfolioHealthUtils.getDateRangeFilter(dayRange);
      DateTime cutoffDateTime = DateTime.newInstance(
        cutoffDate.year(),
        cutoffDate.month(),
        cutoffDate.day()
      );

      // 1. Aggregate Account Health
      overview.accountHealth = getAccountHealthAggregate(cutoffDateTime);

      // 2. Aggregate Pipeline Health
      overview.pipelineHealth = getPipelineHealthAggregate(cutoffDateTime);

      // 3. Aggregate Service Health
      overview.serviceHealth = getServiceHealthAggregate(cutoffDateTime);

      // 4. Aggregate Team Performance
      overview.teamHealth = getTeamHealthAggregate(cutoffDateTime);
    } catch (Exception e) {
      System.debug('Error in getPortfolioOverview: ' + e.getMessage());
      overview.errorMessage =
        'Unable to load portfolio overview: ' + e.getMessage();
    }

    return overview;
  }

  /**
   * Calculate aggregate account health across portfolio
   */
  private static PortfolioOverviewData.AccountPortfolioHealth getAccountHealthAggregate(
    DateTime cutoffDateTime
  ) {
    PortfolioOverviewData.AccountPortfolioHealth accountHealth = new PortfolioOverviewData.AccountPortfolioHealth();

    try {
      // Query all accounts with recent activity
      // Query accounts with recent opportunities
      Set<Id> accountIds = new Set<Id>();
      for (Opportunity opp : [
        SELECT AccountId
        FROM Opportunity
        WHERE CreatedDate >= :cutoffDateTime OR LastModifiedDate >= :cutoffDateTime
        LIMIT 500
      ]) {
        if (opp.AccountId != null) {
          accountIds.add(opp.AccountId);
        }
      }
      
      // Add accounts with recent cases
      for (Case c : [
        SELECT AccountId
        FROM Case
        WHERE CreatedDate >= :cutoffDateTime
        LIMIT 500
      ]) {
        if (c.AccountId != null) {
          accountIds.add(c.AccountId);
        }
      }
      
      List<Account> accounts = [
        SELECT
          Id,
          Name,
          (SELECT Id FROM Opportunities WHERE CreatedDate >= :cutoffDateTime),
          (SELECT Id FROM Cases WHERE CreatedDate >= :cutoffDateTime),
          (
            SELECT Id
            FROM Tasks
            WHERE CreatedDate >= :cutoffDateTime
            LIMIT 1
          )
        FROM Account
        WHERE Id IN :accountIds
        LIMIT 200
      ];

      accountHealth.totalAccounts = accounts.size();

      // For portfolio view, we'll calculate a simplified health score
      // based on activity levels and case volume
      List<Decimal> scores = new List<Decimal>();
      Integer atRiskCount = 0;

      for (Account acc : accounts) {
        Decimal score = calculateSimplifiedAccountScore(acc);
        scores.add(score);

        // Count at-risk accounts (score < 40)
        if (score < 40) {
          atRiskCount++;
        }
      }

      accountHealth.atRiskAccounts = atRiskCount;
      accountHealth.score = Integer.valueOf(
        PortfolioHealthUtils.calculateAverageScore(scores)
      );
      accountHealth.status = PortfolioHealthUtils.getHealthStatus(
        accountHealth.score
      );
      accountHealth.trend = 'Stable'; // Could be enhanced with historical comparison

      // Generate top insights
      accountHealth.topInsights = new List<String>{
        'Total active accounts: <b>' +
          accountHealth.totalAccounts +
          '</b>',
        'At-risk accounts requiring attention: <b>' +
          accountHealth.atRiskAccounts +
          '</b>'
      };
    } catch (Exception e) {
      System.debug('Error in getAccountHealthAggregate: ' + e.getMessage());
    }

    return accountHealth;
  }

  /**
   * Calculate aggregate pipeline health
   */
  private static PortfolioOverviewData.PipelinePortfolioHealth getPipelineHealthAggregate(
    DateTime cutoffDateTime
  ) {
    PortfolioOverviewData.PipelinePortfolioHealth pipelineHealth = new PortfolioOverviewData.PipelinePortfolioHealth();

    try {
      // Query all opportunities
      List<Opportunity> opportunities = [
        SELECT
          Id,
          Name,
          Amount,
          StageName,
          CloseDate,
          IsClosed,
          IsWon,
          CreatedDate,
          LastModifiedDate
        FROM Opportunity
        WHERE
          (IsClosed = FALSE)
          OR (IsClosed = TRUE AND CloseDate >= :cutoffDateTime.date())
        LIMIT 500
      ];

      Decimal totalPipeline = 0;
      Decimal totalRevenue = 0;
      Integer atRiskCount = 0;
      List<Decimal> scores = new List<Decimal>();

      for (Opportunity opp : opportunities) {
        // Add to pipeline if open
        if (!opp.IsClosed && opp.Amount != null) {
          totalPipeline += opp.Amount;
        }

        // Add to revenue if closed won in period
        if (
          opp.IsWon &&
          opp.CloseDate >= cutoffDateTime.date() &&
          opp.Amount != null
        ) {
          totalRevenue += opp.Amount;
        }

        // Calculate simplified deal health score
        Decimal score = calculateSimplifiedDealScore(opp);
        scores.add(score);

        // Count at-risk deals (past due or low score)
        if (!opp.IsClosed && opp.CloseDate < Date.today()) {
          atRiskCount++;
        }
      }

      pipelineHealth.totalPipelineValue = totalPipeline;
      pipelineHealth.revenue = totalRevenue;
      pipelineHealth.atRiskDeals = atRiskCount;
      pipelineHealth.score = Integer.valueOf(
        PortfolioHealthUtils.calculateAverageScore(scores)
      );
      pipelineHealth.status = PortfolioHealthUtils.getHealthStatus(
        pipelineHealth.score
      );
      pipelineHealth.trend = 'Stable';

      // Generate top insights
      pipelineHealth.topInsights = new List<String>{
        'Total pipeline value: <b>' +
          PortfolioHealthUtils.formatCurrency(totalPipeline) +
          '</b>',
        'Revenue closed: <b>' +
          PortfolioHealthUtils.formatCurrency(totalRevenue) +
          '</b>'
      };
    } catch (Exception e) {
      System.debug('Error in getPipelineHealthAggregate: ' + e.getMessage());
    }

    return pipelineHealth;
  }

  /**
   * Calculate aggregate service health
   */
  private static PortfolioOverviewData.ServicePortfolioHealth getServiceHealthAggregate(
    DateTime cutoffDateTime
  ) {
    PortfolioOverviewData.ServicePortfolioHealth serviceHealth = new PortfolioOverviewData.ServicePortfolioHealth();

    try {
      // Query cases
      List<Case> cases = [
        SELECT
          Id,
          CaseNumber,
          Priority,
          Status,
          CreatedDate,
          ClosedDate,
          IsClosed
        FROM Case
        WHERE CreatedDate >= :cutoffDateTime
        LIMIT 500
      ];

      Integer totalCases = cases.size();
      Integer highPriority = 0;
      Decimal totalResolutionDays = 0;
      Integer closedCases = 0;
      List<Decimal> scores = new List<Decimal>();

      for (Case c : cases) {
        // Count high priority cases
        if (c.Priority == 'High' || c.Priority == 'Urgent') {
          highPriority++;
        }

        // Calculate resolution time for closed cases
        if (c.IsClosed && c.ClosedDate != null) {
          Integer resolutionDays = c.CreatedDate.date()
            .daysBetween(c.ClosedDate.date());
          totalResolutionDays += resolutionDays;
          closedCases++;
        }

        // Calculate simplified case score
        Decimal score = calculateSimplifiedCaseScore(c);
        scores.add(score);
      }

      serviceHealth.totalCases = totalCases;
      serviceHealth.highPriorityCases = highPriority;
      serviceHealth.avgResolutionTime = closedCases > 0
        ? (totalResolutionDays / closedCases)
        : 0;
      serviceHealth.score = Integer.valueOf(
        PortfolioHealthUtils.calculateAverageScore(scores)
      );
      serviceHealth.status = PortfolioHealthUtils.getHealthStatus(
        serviceHealth.score
      );
      serviceHealth.trend = 'Stable';

      // Generate top insights
      serviceHealth.topInsights = new List<String>{
        'Total cases: <b>' + totalCases + '</b>',
        'High priority cases: <b>' + highPriority + '</b>'
      };
    } catch (Exception e) {
      System.debug('Error in getServiceHealthAggregate: ' + e.getMessage());
    }

    return serviceHealth;
  }

  /**
   * Calculate aggregate team performance
   */
  private static PortfolioOverviewData.TeamPortfolioHealth getTeamHealthAggregate(
    DateTime cutoffDateTime
  ) {
    PortfolioOverviewData.TeamPortfolioHealth teamHealth = new PortfolioOverviewData.TeamPortfolioHealth();

    try {
      // Query active users with role (sellers)
      List<User> users = [
        SELECT Id, Name, UserRoleId
        FROM User
        WHERE
          IsActive = TRUE
          AND UserRoleId != NULL
          AND (Profile.Name = 'System Administrator'
          OR Profile.Name = 'Standard User')
        LIMIT 100
      ];

      teamHealth.totalReps = users.size();

      // For each rep, calculate simplified performance score
      List<Decimal> scores = new List<Decimal>();
      Integer topPerformersCount = 0;
      Integer needsCoachingCount = 0;

      for (User u : users) {
        Decimal score = calculateSimplifiedRepScore(u.Id, cutoffDateTime);
        scores.add(score);

        if (score >= 80) {
          topPerformersCount++;
        } else if (score < 40) {
          needsCoachingCount++;
        }
      }

      teamHealth.topPerformers = topPerformersCount;
      teamHealth.needsCoaching = needsCoachingCount;
      teamHealth.score = Integer.valueOf(
        PortfolioHealthUtils.calculateAverageScore(scores)
      );
      teamHealth.status = PortfolioHealthUtils.getHealthStatus(
        teamHealth.score
      );
      teamHealth.trend = 'Stable';

      // Generate top insights
      teamHealth.topInsights = new List<String>{
        'Total reps: <b>' + teamHealth.totalReps + '</b>',
        'Top performers: <b>' + teamHealth.topPerformers + '</b>'
      };
    } catch (Exception e) {
      System.debug('Error in getTeamHealthAggregate: ' + e.getMessage());
    }

    return teamHealth;
  }

  // ============= Simplified Scoring Methods =============

  /**
   * Calculate simplified account health score
   */
  private static Decimal calculateSimplifiedAccountScore(Account acc) {
    Decimal score = 50; // Start at moderate

    // Boost score for opportunities
    if (acc.Opportunities != null && acc.Opportunities.size() > 0) {
      score += 20;
    }

    // Reduce score for many cases
    if (acc.Cases != null && acc.Cases.size() > 3) {
      score -= 20;
    } else if (acc.Cases != null && acc.Cases.size() > 0) {
      score -= 5;
    }

    // Boost score for recent activity
    if (acc.Tasks != null && acc.Tasks.size() > 0) {
      score += 10;
    }

    // Ensure score is within 0-100 range
    if (score < 0)
      score = 0;
    if (score > 100)
      score = 100;

    return score;
  }

  /**
   * Calculate simplified deal health score
   */
  private static Decimal calculateSimplifiedDealScore(Opportunity opp) {
    if (opp.IsClosed && opp.IsWon) {
      return 95; // Closed won = excellent
    }
    if (opp.IsClosed && !opp.IsWon) {
      return 0; // Closed lost = poor
    }

    Decimal score = 60; // Start at good for open deals

    // Check close date
    if (opp.CloseDate != null) {
      Integer daysToClose = Date.today().daysBetween(opp.CloseDate);
      if (daysToClose < 0) {
        score -= 30; // Past due
      } else if (daysToClose < 7) {
        score += 10; // Closing soon
      }
    }

    // Check stage
    if (opp.StageName != null) {
      if (opp.StageName.containsIgnoreCase('Closed')) {
        score -= 40;
      } else if (opp.StageName.containsIgnoreCase('Negotiat')) {
        score += 20;
      } else if (opp.StageName.containsIgnoreCase('Proposal')) {
        score += 10;
      }
    }

    if (score < 0)
      score = 0;
    if (score > 100)
      score = 100;

    return score;
  }

  /**
   * Calculate simplified case health score
   */
  private static Decimal calculateSimplifiedCaseScore(Case c) {
    Decimal score = 70; // Start at good

    // Reduce score for high priority
    if (c.Priority == 'High' || c.Priority == 'Urgent') {
      score -= 30;
    }

    // Boost score if closed
    if (c.IsClosed) {
      score += 20;
    }

    // Reduce score for age
    Integer age = c.CreatedDate.date().daysBetween(Date.today());
    if (age > 30) {
      score -= 20;
    } else if (age > 14) {
      score -= 10;
    }

    if (score < 0)
      score = 0;
    if (score > 100)
      score = 100;

    return score;
  }

  /**
   * Calculate simplified rep performance score
   */
  private static Decimal calculateSimplifiedRepScore(
    Id userId,
    DateTime cutoffDateTime
  ) {
    Decimal score = 50; // Start at moderate

    try {
      // Count activities
      Integer activityCount = [
        SELECT COUNT()
        FROM Task
        WHERE OwnerId = :userId AND CreatedDate >= :cutoffDateTime
      ];

      // Boost score for activity
      if (activityCount > 50) {
        score += 30;
      } else if (activityCount > 25) {
        score += 20;
      } else if (activityCount > 10) {
        score += 10;
      }

      // Count won opportunities
      Integer wonCount = [
        SELECT COUNT()
        FROM Opportunity
        WHERE OwnerId = :userId AND IsWon = TRUE AND CloseDate >= :cutoffDateTime.date()
      ];

      if (wonCount > 0) {
        score += 20;
      }
    } catch (Exception e) {
      System.debug('Error calculating rep score: ' + e.getMessage());
    }

    if (score < 0)
      score = 0;
    if (score > 100)
      score = 100;

    return score;
  }
}

