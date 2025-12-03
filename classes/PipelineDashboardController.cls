/**
 * Controller for Pipeline Dashboard view
 * Returns all open opportunities with health badges
 */
public with sharing class PipelineDashboardController {
  /**
   * Get all open opportunities with health scores
   * @param stageFilter Optional stage name to filter by
   * @param ownerFilter Optional owner name to filter by
   * @return List of pipeline deal data
   */
  @AuraEnabled(cacheable=false)
  public static List<PipelineDealData> getPipelineDeals(
    String stageFilter,
    String ownerFilter
  ) {
    List<PipelineDealData> deals = new List<PipelineDealData>();

    try {
      // Build dynamic query
      String query =
        'SELECT Id, Name, AccountId, Account.Name, StageName, Amount, CloseDate, OwnerId, Owner.Name ' +
        'FROM Opportunity ' +
        'WHERE IsClosed = FALSE';

      // Add filters
      if (String.isNotBlank(stageFilter) && stageFilter != 'All') {
        query += ' AND StageName = :stageFilter';
      }

      if (String.isNotBlank(ownerFilter) && ownerFilter != 'All') {
        query += ' AND Owner.Name = :ownerFilter';
      }

      query += ' ORDER BY CloseDate ASC LIMIT 500';

      List<Opportunity> opportunities = Database.query(query);

      // Process each opportunity
      for (Opportunity opp : opportunities) {
        PipelineDealData deal = new PipelineDealData();
        deal.opportunityId = opp.Id;
        deal.opportunityName = opp.Name;
        deal.accountName = opp.Account?.Name;
        deal.stageName = opp.StageName;
        deal.amount = opp.Amount != null ? opp.Amount : 0;
        deal.closeDate = opp.CloseDate;
        deal.ownerName = opp.Owner?.Name;

        // Calculate days to close
        if (opp.CloseDate != null) {
          deal.daysToClose = Date.today().daysBetween(opp.CloseDate);
          deal.isPastDue = opp.CloseDate < Date.today();
        }

        // Calculate simplified health score
        deal.healthScore = calculateDealHealthScore(opp);
        deal.healthStatus = PortfolioHealthUtils.getHealthStatus(
          deal.healthScore
        );

        deals.add(deal);
      }
    } catch (Exception e) {
      System.debug('Error in getPipelineDeals: ' + e.getMessage());
      throw new AuraHandledException(
        'Unable to load pipeline deals: ' + e.getMessage()
      );
    }

    return deals;
  }

  /**
   * Get available stage picklist values
   * @return List of stage names
   */
  @AuraEnabled(cacheable=true)
  public static List<String> getStageOptions() {
    List<String> stages = new List<String>{ 'All' };

    try {
      Schema.DescribeFieldResult fieldResult = Opportunity.StageName.getDescribe();
      List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();

      for (Schema.PicklistEntry entry : ple) {
        if (entry.isActive()) {
          stages.add(entry.getLabel());
        }
      }
    } catch (Exception e) {
      System.debug('Error getting stage options: ' + e.getMessage());
    }

    return stages;
  }

  /**
   * Calculate simplified deal health score
   */
  private static Integer calculateDealHealthScore(Opportunity opp) {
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
      if (
        opp.StageName.containsIgnoreCase('Closed') ||
        opp.StageName.containsIgnoreCase('Lost')
      ) {
        score -= 40;
      } else if (opp.StageName.containsIgnoreCase('Negotiat')) {
        score += 20;
      } else if (opp.StageName.containsIgnoreCase('Proposal')) {
        score += 10;
      } else if (
        opp.StageName.containsIgnoreCase('Prospect') ||
        opp.StageName.containsIgnoreCase('Qualif')
      ) {
        score -= 10;
      }
    }

    // Ensure score is within 0-100 range
    if (score < 0)
      score = 0;
    if (score > 100)
      score = 100;

    return Integer.valueOf(score);
  }
}

