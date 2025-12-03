/**
 * Data container for At-Risk Accounts view
 */
public class AtRiskAccountData {
  @AuraEnabled
  public Id accountId { get; set; }

  @AuraEnabled
  public String accountName { get; set; }

  @AuraEnabled
  public Integer healthScore { get; set; }

  @AuraEnabled
  public String healthStatus { get; set; }

  @AuraEnabled
  public List<String> topRecommendations { get; set; }

  @AuraEnabled
  public Integer openCases { get; set; }

  @AuraEnabled
  public Integer activeOpportunities { get; set; }

  @AuraEnabled
  public Decimal pipelineValue { get; set; }

  public AtRiskAccountData() {
    this.topRecommendations = new List<String>();
    this.openCases = 0;
    this.activeOpportunities = 0;
    this.pipelineValue = 0;
  }
}

