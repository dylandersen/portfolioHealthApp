import { LightningElement, track } from "lwc";
import getServiceOverview from "@salesforce/apex/ServiceOverviewController.getServiceOverview";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { NavigationMixin } from "lightning/navigation";

export default class ServiceOverview extends NavigationMixin(
  LightningElement
) {
  @track serviceData;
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

    getServiceOverview({ dayRange: this.selectedDayRange })
      .then((result) => {
        this.serviceData = result;
      })
      .catch((error) => {
        this.hasError = true;
        this.errorMessage = "Unable to load service overview data.";
        console.error("Error loading service data:", error);
        this.showToast(
          "Error",
          "Failed to load service overview: " +
            (error.body?.message || error.message),
          "error"
        );
      })
      .finally(() => {
        this.isLoading = false;
      });
  }

  handleCaseClick(event) {
    const caseId = event.currentTarget.dataset.caseId;
    this.navigateToRecord(caseId, "Case");
  }

  navigateToRecord(recordId, objectApiName) {
    this[NavigationMixin.Navigate]({
      type: "standard__recordPage",
      attributes: {
        recordId: recordId,
        objectApiName: objectApiName,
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

  get hasData() {
    return this.serviceData && !this.isLoading;
  }

  get hasHighPriorityCases() {
    return (
      this.serviceData?.highPriorityCasesList &&
      this.serviceData.highPriorityCasesList.length > 0
    );
  }
}

