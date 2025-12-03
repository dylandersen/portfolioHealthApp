import { LightningElement, track } from "lwc";
import getPortfolioOverview from "@salesforce/apex/PortfolioHealthController.getPortfolioOverview";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { NavigationMixin } from "lightning/navigation";

export default class PortfolioOverview extends NavigationMixin(
  LightningElement
) {
  @track selectedDayRange = 30;
  @track portfolioData;
  @track isLoading = false;
  @track hasError = false;
  @track errorMessage = "";

  dayRangeOptions = [
    { label: "Last 30 Days", value: 30 },
    { label: "Last 60 Days", value: 60 },
    { label: "Last 90 Days", value: 90 }
  ];

  connectedCallback() {
    // Auto-load on initial render
    this.handleAnalyze();
  }

  handleDayRangeChange(event) {
    this.selectedDayRange = parseInt(event.detail.value, 10);
    this.handleAnalyze();
  }

  handleAnalyze() {
    this.isLoading = true;
    this.hasError = false;
    this.errorMessage = "";

    getPortfolioOverview({ dayRange: this.selectedDayRange })
      .then((result) => {
        this.portfolioData = result;
        if (result.errorMessage) {
          this.hasError = true;
          this.errorMessage = result.errorMessage;
        }
      })
      .catch((error) => {
        this.hasError = true;
        this.errorMessage = "Unable to load portfolio health data.";
        console.error("Error loading portfolio data:", error);
        this.showToast(
          "Error",
          "Failed to load portfolio health: " +
            (error.body?.message || error.message),
          "error"
        );
      })
      .finally(() => {
        this.isLoading = false;
      });
  }

  showToast(title, message, variant) {
    const event = new ShowToastEvent({
      title: title,
      message: message,
      variant: variant
    });
    this.dispatchEvent(event);
  }

  // Navigation handlers
  handleViewAccounts() {
    this.navigateToTab("At_Risk_Accounts");
  }

  handleViewPipeline() {
    this.navigateToTab("Deal_Pipeline");
  }

  handleViewService() {
    this.navigateToTab("Service_Overview");
  }

  handleViewTeam() {
    this.navigateToTab("Team_Performance");
  }

  navigateToTab(tabName) {
    this[NavigationMixin.Navigate]({
      type: "standard__navItemPage",
      attributes: {
        apiName: tabName
      }
    });
  }

  // Account Health getters
  get accountScore() {
    return this.portfolioData?.accountHealth?.score || 0;
  }

  get accountStatus() {
    return this.portfolioData?.accountHealth?.status || "Unknown";
  }

  get accountScoreColor() {
    return this.getScoreColor(this.accountScore);
  }

  get accountProgressDashOffset() {
    return this.calculateProgressDashOffset(this.accountScore);
  }

  get accountInsights() {
    return this.portfolioData?.accountHealth?.topInsights || [];
  }

  // Pipeline Health getters
  get pipelineScore() {
    return this.portfolioData?.pipelineHealth?.score || 0;
  }

  get pipelineStatus() {
    return this.portfolioData?.pipelineHealth?.status || "Unknown";
  }

  get pipelineScoreColor() {
    return this.getScoreColor(this.pipelineScore);
  }

  get pipelineProgressDashOffset() {
    return this.calculateProgressDashOffset(this.pipelineScore);
  }

  get pipelineInsights() {
    return this.portfolioData?.pipelineHealth?.topInsights || [];
  }

  // Service Health getters
  get serviceScore() {
    return this.portfolioData?.serviceHealth?.score || 0;
  }

  get serviceStatus() {
    return this.portfolioData?.serviceHealth?.status || "Unknown";
  }

  get serviceScoreColor() {
    return this.getScoreColor(this.serviceScore);
  }

  get serviceProgressDashOffset() {
    return this.calculateProgressDashOffset(this.serviceScore);
  }

  get serviceInsights() {
    return this.portfolioData?.serviceHealth?.topInsights || [];
  }

  // Team Performance getters
  get teamScore() {
    return this.portfolioData?.teamHealth?.score || 0;
  }

  get teamStatus() {
    return this.portfolioData?.teamHealth?.status || "Unknown";
  }

  get teamScoreColor() {
    return this.getScoreColor(this.teamScore);
  }

  get teamProgressDashOffset() {
    return this.calculateProgressDashOffset(this.teamScore);
  }

  get teamInsights() {
    return this.portfolioData?.teamHealth?.topInsights || [];
  }

  // Shared utility methods
  getScoreColor(score) {
    if (score >= 80) return "#4bca81"; // Green - Excellent/Good
    if (score >= 60) return "#ffb75d"; // Yellow - Moderate
    if (score >= 40) return "#fe9339"; // Orange - At Risk
    return "#ea001e"; // Red - Critical
  }

  calculateProgressDashOffset(score) {
    const circumference = 2 * Math.PI * 70; // radius = 70
    const progress = score / 100;
    return circumference * (1 - progress);
  }

  get progressDashArray() {
    return 2 * Math.PI * 70;
  }

  get hasData() {
    return this.portfolioData && !this.isLoading;
  }

  renderedCallback() {
    if (this.portfolioData && !this.isLoading) {
      // Render account insights
      this.renderInsights('account', this.accountInsights);
      // Render pipeline insights
      this.renderInsights('pipeline', this.pipelineInsights);
      // Render service insights
      this.renderInsights('service', this.serviceInsights);
      // Render team insights
      this.renderInsights('team', this.teamInsights);
    }
  }

  renderInsights(section, insights) {
    const container = this.template.querySelector(
      `[data-section="${section}"]`
    );
    if (container && insights && insights.length > 0) {
      container.innerHTML = insights
        .map((insight) => `<div class="insight-item">${insight}</div>`)
        .join('');
    }
  }
}

