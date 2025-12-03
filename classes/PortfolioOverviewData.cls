/**
 * Data container for Portfolio Overview dashboard
 */
public class PortfolioOverviewData {
  @AuraEnabled
  public AccountPortfolioHealth accountHealth { get; set; }

  @AuraEnabled
  public PipelinePortfolioHealth pipelineHealth { get; set; }

  @AuraEnabled
  public ServicePortfolioHealth serviceHealth { get; set; }

  @AuraEnabled
  public TeamPortfolioHealth teamHealth { get; set; }

  @AuraEnabled
  public String errorMessage { get; set; }

  public PortfolioOverviewData() {
    this.accountHealth = new AccountPortfolioHealth();
    this.pipelineHealth = new PipelinePortfolioHealth();
    this.serviceHealth = new ServicePortfolioHealth();
    this.teamHealth = new TeamPortfolioHealth();
  }

  // Inner classes for each health area
  public class AccountPortfolioHealth {
    @AuraEnabled
    public Integer score { get; set; }

    @AuraEnabled
    public String status { get; set; }

    @AuraEnabled
    public String trend { get; set; }

    @AuraEnabled
    public Integer totalAccounts { get; set; }

    @AuraEnabled
    public Integer atRiskAccounts { get; set; }

    @AuraEnabled
    public List<String> topInsights { get; set; }

    public AccountPortfolioHealth() {
      this.score = 0;
      this.status = 'Unknown';
      this.trend = 'Stable';
      this.totalAccounts = 0;
      this.atRiskAccounts = 0;
      this.topInsights = new List<String>();
    }
  }

  public class PipelinePortfolioHealth {
    @AuraEnabled
    public Integer score { get; set; }

    @AuraEnabled
    public String status { get; set; }

    @AuraEnabled
    public String trend { get; set; }

    @AuraEnabled
    public Decimal totalPipelineValue { get; set; }

    @AuraEnabled
    public Decimal revenue { get; set; }

    @AuraEnabled
    public Integer atRiskDeals { get; set; }

    @AuraEnabled
    public List<String> topInsights { get; set; }

    public PipelinePortfolioHealth() {
      this.score = 0;
      this.status = 'Unknown';
      this.trend = 'Stable';
      this.totalPipelineValue = 0;
      this.revenue = 0;
      this.atRiskDeals = 0;
      this.topInsights = new List<String>();
    }
  }

  public class ServicePortfolioHealth {
    @AuraEnabled
    public Integer score { get; set; }

    @AuraEnabled
    public String status { get; set; }

    @AuraEnabled
    public String trend { get; set; }

    @AuraEnabled
    public Integer totalCases { get; set; }

    @AuraEnabled
    public Integer highPriorityCases { get; set; }

    @AuraEnabled
    public Decimal avgResolutionTime { get; set; }

    @AuraEnabled
    public List<String> topInsights { get; set; }

    public ServicePortfolioHealth() {
      this.score = 0;
      this.status = 'Unknown';
      this.trend = 'Stable';
      this.totalCases = 0;
      this.highPriorityCases = 0;
      this.avgResolutionTime = 0;
      this.topInsights = new List<String>();
    }
  }

  public class TeamPortfolioHealth {
    @AuraEnabled
    public Integer score { get; set; }

    @AuraEnabled
    public String status { get; set; }

    @AuraEnabled
    public String trend { get; set; }

    @AuraEnabled
    public Integer totalReps { get; set; }

    @AuraEnabled
    public Integer topPerformers { get; set; }

    @AuraEnabled
    public Integer needsCoaching { get; set; }

    @AuraEnabled
    public List<String> topInsights { get; set; }

    public TeamPortfolioHealth() {
      this.score = 0;
      this.status = 'Unknown';
      this.trend = 'Stable';
      this.totalReps = 0;
      this.topPerformers = 0;
      this.needsCoaching = 0;
      this.topInsights = new List<String>();
    }
  }
}

