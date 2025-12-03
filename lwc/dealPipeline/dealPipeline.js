import { LightningElement, track, wire } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import getPipelineDeals from "@salesforce/apex/PipelineDashboardController.getPipelineDeals";
import getStageOptions from "@salesforce/apex/PipelineDashboardController.getStageOptions";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

const columns = [
  {
    label: "Opportunity",
    fieldName: "opportunityUrl",
    type: "url",
    typeAttributes: { label: { fieldName: "opportunityName" }, target: "_blank" }
  },
  { label: "Account", fieldName: "accountName", type: "text" },
  { label: "Stage", fieldName: "stageName", type: "text" },
  {
    label: "Amount",
    fieldName: "amount",
    type: "currency",
    cellAttributes: { alignment: "left" }
  },
  { label: "Close Date", fieldName: "closeDate", type: "date" },
  { label: "Owner", fieldName: "ownerName", type: "text" },
  {
    label: "Health Score",
    fieldName: "healthScore",
    type: "number",
    cellAttributes: {
      class: { fieldName: "healthScoreClass" }
    }
  },
  {
    label: "Status",
    fieldName: "healthStatus",
    type: "text",
    cellAttributes: {
      class: { fieldName: "healthStatusClass" }
    }
  }
];

export default class DealPipeline extends NavigationMixin(LightningElement) {
  @track deals = [];
  @track filteredDeals = [];
  @track isLoading = false;
  @track hasError = false;
  @track errorMessage = "";
  @track stageFilter = "All";
  @track ownerFilter = "All";
  @track stageOptions = [];

  columns = columns;

  connectedCallback() {
    this.loadStageOptions();
    this.handleLoad();
  }

  @wire(getStageOptions)
  wiredStageOptions({ error, data }) {
    if (data) {
      this.stageOptions = data.map((stage) => ({
        label: stage,
        value: stage
      }));
    } else if (error) {
      console.error("Error loading stage options:", error);
    }
  }

  loadStageOptions() {
    // Already wired above
  }

  handleLoad() {
    this.isLoading = true;
    this.hasError = false;
    this.errorMessage = "";

    getPipelineDeals({
      stageFilter: this.stageFilter,
      ownerFilter: this.ownerFilter
    })
      .then((result) => {
        this.deals = result.map((deal) => ({
          ...deal,
          opportunityUrl: `/${deal.opportunityId}`,
          healthScoreClass: this.getScoreClass(deal.healthScore),
          healthStatusClass: this.getStatusClass(deal.healthStatus)
        }));
        this.filteredDeals = [...this.deals];
      })
      .catch((error) => {
        this.hasError = true;
        this.errorMessage = "Unable to load pipeline deals.";
        console.error("Error loading pipeline:", error);
        this.showToast(
          "Error",
          "Failed to load pipeline: " + (error.body?.message || error.message),
          "error"
        );
      })
      .finally(() => {
        this.isLoading = false;
      });
  }

  handleStageFilterChange(event) {
    this.stageFilter = event.detail.value;
    this.handleLoad();
  }

  getScoreClass(score) {
    if (score >= 80) return "slds-text-color_success";
    if (score >= 60) return "slds-text-color_default";
    if (score >= 40) return "slds-text-color_warning";
    return "slds-text-color_error";
  }

  getStatusClass(status) {
    const statusLower = status?.toLowerCase() || "";
    if (statusLower.includes("excellent") || statusLower.includes("good"))
      return "status-good";
    if (statusLower.includes("moderate")) return "status-moderate";
    if (statusLower.includes("risk")) return "status-at-risk";
    if (statusLower.includes("critical")) return "status-critical";
    return "";
  }

  showToast(title, message, variant) {
    const event = new ShowToastEvent({
      title: title,
      message: message,
      variant: variant
    });
    this.dispatchEvent(event);
  }

  get hasDeals() {
    return this.filteredDeals && this.filteredDeals.length > 0;
  }
}

