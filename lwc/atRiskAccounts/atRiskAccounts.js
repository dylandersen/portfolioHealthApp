import { LightningElement, track } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import getAtRiskAccounts from "@salesforce/apex/AtRiskAccountsController.getAtRiskAccounts";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

export default class AtRiskAccounts extends NavigationMixin(
  LightningElement
) {
  @track atRiskAccounts = [];
  @track isLoading = false;
  @track hasError = false;
  @track errorMessage = "";
  @track selectedAccountId = null;

  connectedCallback() {
    this.handleLoad();
  }

  handleLoad() {
    this.isLoading = true;
    this.hasError = false;
    this.errorMessage = "";

    getAtRiskAccounts()
      .then((result) => {
        this.atRiskAccounts = result.map((account) => ({
          ...account,
          pipelineValueFormatted: this.formatCurrency(account.pipelineValue),
          scoreColor: this.getScoreColor(account.healthScore),
          progressDashOffset: this.calculateProgressDashOffset(
            account.healthScore
          )
        }));
      })
      .catch((error) => {
        this.hasError = true;
        this.errorMessage = "Unable to load at-risk accounts data.";
        console.error("Error loading at-risk accounts:", error);
        this.showToast(
          "Error",
          "Failed to load at-risk accounts: " +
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

  getScoreColor(score) {
    if (score >= 80) return "#4bca81";
    if (score >= 60) return "#ffb75d";
    if (score >= 40) return "#fe9339";
    return "#ea001e";
  }

  calculateProgressDashOffset(score) {
    const circumference = 2 * Math.PI * 50; // radius = 50
    const progress = score / 100;
    return circumference * (1 - progress);
  }

  get progressDashArray() {
    return 2 * Math.PI * 50;
  }

  get hasAccounts() {
    return this.atRiskAccounts && this.atRiskAccounts.length > 0;
  }

  handleAccountClick(event) {
    const accountId = event.currentTarget.dataset.accountId;
    this.navigateToRecord(accountId);
  }

  handleAnalyzeFullHealth(event) {
    const accountId = event.currentTarget.dataset.accountId;
    // This will be wired up with sidebar in integration phase
    this.showToast(
      "Info",
      "Full health analysis will be available in sidebar",
      "info"
    );
  }

  navigateToRecord(recordId) {
    this[NavigationMixin.Navigate]({
      type: "standard__recordPage",
      attributes: {
        recordId: recordId,
        objectApiName: "Account",
        actionName: "view"
      }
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

  renderedCallback() {
    // Render HTML content in recommendations
    const recommendationDivs = this.template.querySelectorAll(
      ".recommendation-item"
    );
    this.atRiskAccounts.forEach((account, index) => {
      if (account.topRecommendations && account.topRecommendations.length > 0) {
        account.topRecommendations.forEach((rec, recIndex) => {
          const selector = `[data-account-index="${index}"][data-rec-index="${recIndex}"]`;
          const div = this.template.querySelector(selector);
          if (div) {
            div.innerHTML = rec;
          }
        });
      }
    });
  }
}

