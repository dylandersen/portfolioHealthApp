/**
 * Data container for Team Performance view
 */
public class TeamRepData {
  @AuraEnabled
  public Id userId { get; set; }

  @AuraEnabled
  public String name { get; set; }

  @AuraEnabled
  public Integer performanceScore { get; set; }

  @AuraEnabled
  public String performanceStatus { get; set; }

  @AuraEnabled
  public Integer activityCount { get; set; }

  @AuraEnabled
  public Integer dealsWon { get; set; }

  @AuraEnabled
  public Decimal revenue { get; set; }

  @AuraEnabled
  public Decimal winRate { get; set; }

  public TeamRepData() {
    this.performanceScore = 0;
    this.performanceStatus = 'Unknown';
    this.activityCount = 0;
    this.dealsWon = 0;
    this.revenue = 0;
    this.winRate = 0;
  }
}

