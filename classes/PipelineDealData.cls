/**
 * Data container for Pipeline Dashboard view
 */
public class PipelineDealData {
  @AuraEnabled
  public Id opportunityId { get; set; }

  @AuraEnabled
  public String opportunityName { get; set; }

  @AuraEnabled
  public String accountName { get; set; }

  @AuraEnabled
  public String stageName { get; set; }

  @AuraEnabled
  public Decimal amount { get; set; }

  @AuraEnabled
  public Date closeDate { get; set; }

  @AuraEnabled
  public Integer healthScore { get; set; }

  @AuraEnabled
  public String healthStatus { get; set; }

  @AuraEnabled
  public String ownerName { get; set; }

  @AuraEnabled
  public Integer daysToClose { get; set; }

  @AuraEnabled
  public Boolean isPastDue { get; set; }

  public PipelineDealData() {
    this.amount = 0;
    this.healthScore = 0;
    this.daysToClose = 0;
    this.isPastDue = false;
  }
}

