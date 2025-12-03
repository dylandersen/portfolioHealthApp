import { LightningElement, track } from "lwc";
import getTeamPerformance from "@salesforce/apex/TeamPerformancePortfolioController.getTeamPerformance";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

export default class TeamPerformance extends LightningElement {
  @track teamData = [];
  @track isLoading = false;
  @track hasError = false;
  @track errorMessage = "";
  @track selectedDayRange = 30;

  dayRangeOptions = [
    { label: "Last 30 Days", value: 30 },
    { label: "Last 60 Days", value: 60 },
    { label: "Last 90 Days", value: 90 }
  ];

  connectedCallback() {
    this.handleLoad();
  }

  handleDayRangeChange(event) {
    this.selectedDayRange = parseInt(event.detail.value, 10);
    this.handleLoad();
  }

  handleLoad() {
    this.isLoading = true;
    this.hasError = false;
    this.errorMessage = "";

    getTeamPerformance({ dayRange: this.selectedDayRange })
      .then((result) => {
        this.teamData = result.map((rep) => ({
          ...rep,
          revenueFormatted: this.formatCurrency(rep.revenue),
          statusClass: this.getStatusClass(rep.performanceStatus),
          scoreColor: this.getScoreColor(rep.performanceScore),
          winRateFormatted: rep.winRate ? rep.winRate.toFixed(1) + '%' : '0%'
        }));
      })
      .catch((error) => {
        this.hasError = true;
        this.errorMessage = "Unable to load team performance data.";
        console.error("Error loading team data:", error);
        this.showToast(
          "Error",
          "Failed to load team performance: " +
            (error.body?.message || error.message),
          "error"
        );
      })
      .finally(() => {
        this.isLoading = false;
      });
  }

  formatCurrency(value) {
    if (!value || value === 0) return "$0";
    if (value >= 1000000) {
      return "$" + (value / 1000000).toFixed(1) + "M";
    } else if (value >= 1000) {
      return "$" + (value / 1000).toFixed(1) + "K";
    }
    return "$" + value.toFixed(0);
  }

  getStatusClass(status) {
    if (status === "Crushing It") return "status-crushing";
    if (status === "On Target") return "status-on-target";
    if (status === "Needs Attention") return "status-needs-attention";
    return "status-struggling";
  }

  getScoreColor(score) {
    if (score >= 80) return "#4bca81";
    if (score >= 60) return "#ffb75d";
    if (score >= 40) return "#fe9339";
    return "#ea001e";
  }

  showToast(title, message, variant) {
    const event = new ShowToastEvent({
      title: title,
      message: message,
      variant: variant
    });
    this.dispatchEvent(event);
  }

  get hasTeamData() {
    return this.teamData && this.teamData.length > 0;
  }
}

