/**
 * Data container for Service Overview dashboard
 */
public class ServiceOverviewData {
  @AuraEnabled
  public Integer totalCases { get; set; }

  @AuraEnabled
  public Integer openCases { get; set; }

  @AuraEnabled
  public Integer highPriorityCases { get; set; }

  @AuraEnabled
  public Decimal avgResolutionTime { get; set; }

  @AuraEnabled
  public Decimal slaCompliance { get; set; }

  @AuraEnabled
  public Integer score { get; set; }

  @AuraEnabled
  public String status { get; set; }

  @AuraEnabled
  public List<HighPriorityCaseData> highPriorityCasesList { get; set; }

  @AuraEnabled
  public String errorMessage { get; set; }

  public ServiceOverviewData() {
    this.totalCases = 0;
    this.openCases = 0;
    this.highPriorityCases = 0;
    this.avgResolutionTime = 0;
    this.slaCompliance = 0;
    this.score = 0;
    this.status = 'Unknown';
    this.highPriorityCasesList = new List<HighPriorityCaseData>();
  }

  public class HighPriorityCaseData {
    @AuraEnabled
    public Id caseId { get; set; }

    @AuraEnabled
    public String caseNumber { get; set; }

    @AuraEnabled
    public String subject { get; set; }

    @AuraEnabled
    public String priority { get; set; }

    @AuraEnabled
    public Integer ageInDays { get; set; }

    @AuraEnabled
    public String status { get; set; }
  }
}

