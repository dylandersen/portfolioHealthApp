/**
 * Controller for At-Risk Accounts dashboard
 * Returns top 10 accounts with health status = "At Risk" or "Critical"
 */
public with sharing class AtRiskAccountsController {
  /**
   * Get top 10 at-risk accounts sorted by health score (lowest first)
   * @return List of at-risk account data
   */
  @AuraEnabled(cacheable=false)
  public static List<AtRiskAccountData> getAtRiskAccounts() {
    List<AtRiskAccountData> atRiskAccounts = new List<AtRiskAccountData>();

    try {
      // Query accounts with recent activity (last 90 days)
      Date cutoffDate = Date.today().addDays(-90);
      DateTime cutoffDateTime = DateTime.newInstance(
        cutoffDate.year(),
        cutoffDate.month(),
        cutoffDate.day()
      );

      // Get accounts with recent opportunities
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
          (
            SELECT Id, Amount, StageName, IsClosed
            FROM Opportunities
            WHERE CreatedDate >= :cutoffDateTime OR LastModifiedDate >= :cutoffDateTime
          ),
          (
            SELECT Id, Status, Priority, IsClosed
            FROM Cases
            WHERE CreatedDate >= :cutoffDateTime
          )
        FROM Account
        WHERE Id IN :accountIds
        LIMIT 200
      ];

      // Calculate health scores and filter at-risk accounts
      List<AccountHealthScore> accountScores = new List<AccountHealthScore>();

      for (Account acc : accounts) {
        Integer score = calculateAccountHealthScore(acc);
        String status = PortfolioHealthUtils.getHealthStatus(score);

        // Only include accounts with "At Risk" or "Critical" status
        if (status == 'At Risk' || status == 'Critical') {
          AccountHealthScore ahs = new AccountHealthScore();
          ahs.account = acc;
          ahs.score = score;
          ahs.status = status;
          accountScores.add(ahs);
        }
      }

      // Sort by score (lowest first)
      accountScores.sort();

      // Build response data for top 10
      Integer count = 0;
      for (AccountHealthScore ahs : accountScores) {
        if (count >= 10)
          break;

        AtRiskAccountData data = new AtRiskAccountData();
        data.accountId = ahs.account.Id;
        data.accountName = ahs.account.Name;
        data.healthScore = ahs.score;
        data.healthStatus = ahs.status;

        // Calculate metrics
        Integer openCases = 0;
        Integer activeOpps = 0;
        Decimal pipelineValue = 0;

        if (ahs.account.Cases != null) {
          for (Case c : ahs.account.Cases) {
            if (!c.IsClosed) {
              openCases++;
            }
          }
        }

        if (ahs.account.Opportunities != null) {
          for (Opportunity opp : ahs.account.Opportunities) {
            if (!opp.IsClosed) {
              activeOpps++;
              if (opp.Amount != null) {
                pipelineValue += opp.Amount;
              }
            }
          }
        }

        data.openCases = openCases;
        data.activeOpportunities = activeOpps;
        data.pipelineValue = pipelineValue;

        // Generate top 2 recommendations
        data.topRecommendations = generateRecommendations(
          ahs.account,
          ahs.score
        );

        atRiskAccounts.add(data);
        count++;
      }
    } catch (Exception e) {
      System.debug('Error in getAtRiskAccounts: ' + e.getMessage());
      throw new AuraHandledException(
        'Unable to load at-risk accounts: ' + e.getMessage()
      );
    }

    return atRiskAccounts;
  }

  /**
   * Calculate account health score using simplified logic
   */
  private static Integer calculateAccountHealthScore(Account acc) {
    Decimal score = 50; // Start at moderate

    // Boost score for opportunities
    Integer oppCount = (acc.Opportunities != null)
      ? acc.Opportunities.size()
      : 0;
    if (oppCount > 0) {
      score += 20;
    }

    // Reduce score for many cases
    Integer caseCount = (acc.Cases != null) ? acc.Cases.size() : 0;
    if (caseCount > 3) {
      score -= 30;
    } else if (caseCount > 0) {
      score -= 10;
    }

    // Check for high priority open cases
    if (acc.Cases != null) {
      for (Case c : acc.Cases) {
        if (
          !c.IsClosed &&
          (c.Priority == 'High' || c.Priority == 'Urgent')
        ) {
          score -= 15;
        }
      }
    }

    // Check for stalled opportunities
    if (acc.Opportunities != null) {
      for (Opportunity opp : acc.Opportunities) {
        if (
          !opp.IsClosed &&
          (opp.StageName == 'Prospecting' ||
          opp.StageName == 'Qualification')
        ) {
          score -= 5;
        }
      }
    }

    // Ensure score is within 0-100 range
    if (score < 0)
      score = 0;
    if (score > 100)
      score = 100;

    return Integer.valueOf(score);
  }

  /**
   * Generate top 2 recommendations for at-risk account
   */
  private static List<String> generateRecommendations(
    Account acc,
    Integer score
  ) {
    List<String> recommendations = new List<String>();

    Integer openCases = 0;
    Integer highPriorityCases = 0;
    Integer activeOpps = 0;

    if (acc.Cases != null) {
      for (Case c : acc.Cases) {
        if (!c.IsClosed) {
          openCases++;
          if (c.Priority == 'High' || c.Priority == 'Urgent') {
            highPriorityCases++;
          }
        }
      }
    }

    if (acc.Opportunities != null) {
      for (Opportunity opp : acc.Opportunities) {
        if (!opp.IsClosed) {
          activeOpps++;
        }
      }
    }

    // Generate specific recommendations based on issues
    if (highPriorityCases > 0) {
      recommendations.add(
        'Address <b>' +
          highPriorityCases +
          ' high-priority open case(s)</b> immediately'
      );
    }

    if (openCases > 3) {
      recommendations.add(
        'Reduce case backlog - currently <b>' +
          openCases +
          ' open cases</b>'
      );
    } else if (openCases > 0 && recommendations.size() < 2) {
      recommendations.add(
        'Review and resolve <b>' + openCases + ' open case(s)</b>'
      );
    }

    if (activeOpps == 0 && recommendations.size() < 2) {
      recommendations.add(
        'Create new opportunities to rebuild pipeline'
      );
    }

    if (score < 30 && recommendations.size() < 2) {
      recommendations.add('Schedule executive business review urgently');
    }

    // Default recommendation if list is still empty
    if (recommendations.isEmpty()) {
      recommendations.add('Schedule account health review meeting');
      recommendations.add('Increase engagement and touchpoints');
    }

    // Ensure we return exactly 2 recommendations
    while (recommendations.size() < 2) {
      recommendations.add('Monitor account activity closely');
    }

    return new List<String>{
      recommendations[0],
      recommendations[1]
    };
  }

  /**
   * Inner class for sorting accounts by score
   */
  private class AccountHealthScore implements Comparable {
    public Account account;
    public Integer score;
    public String status;

    public Integer compareTo(Object obj) {
      AccountHealthScore other = (AccountHealthScore) obj;
      // Sort ascending (lowest scores first)
      if (this.score < other.score)
        return -1;
      if (this.score > other.score)
        return 1;
      return 0;
    }
  }
}

