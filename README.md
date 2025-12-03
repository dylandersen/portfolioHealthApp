# Portfolio Health App

**Sales & Service Command Center - Complete Package**

This folder contains all files for the Executive Portfolio Health Lightning App.

## Directory Structure

```
portfolioHealthApp/
├── README.md
├── applications/
│   └── Sales_and_Service_Command_Center.app-meta.xml
├── tabs/
│   ├── Portfolio_Overview.tab-meta.xml
│   ├── At_Risk_Accounts.tab-meta.xml
│   ├── Deal_Pipeline.tab-meta.xml
│   ├── Service_Overview.tab-meta.xml
│   └── Team_Performance.tab-meta.xml
├── flexipages/
│   ├── Portfolio_Overview.flexipage-meta.xml
│   ├── At_Risk_Accounts.flexipage-meta.xml
│   ├── Deal_Pipeline.flexipage-meta.xml
│   ├── Service_Overview.flexipage-meta.xml
│   └── Team_Performance.flexipage-meta.xml
├── classes/
│   ├── PortfolioHealthController.cls/.cls-meta.xml
│   ├── PortfolioHealthUtils.cls/.cls-meta.xml
│   ├── PortfolioOverviewData.cls/.cls-meta.xml
│   ├── AtRiskAccountsController.cls/.cls-meta.xml
│   ├── AtRiskAccountData.cls/.cls-meta.xml
│   ├── PipelineDashboardController.cls/.cls-meta.xml
│   ├── PipelineDealData.cls/.cls-meta.xml
│   ├── ServiceOverviewController.cls/.cls-meta.xml
│   ├── ServiceOverviewData.cls/.cls-meta.xml
│   ├── TeamPerformancePortfolioController.cls/.cls-meta.xml
│   ├── TeamRepData.cls/.cls-meta.xml
│   ├── PortfolioHealthControllerTest.cls/.cls-meta.xml
│   ├── PortfolioHealthUtilsTest.cls/.cls-meta.xml
│   ├── AtRiskAccountsControllerTest.cls/.cls-meta.xml
│   ├── PipelineDashboardControllerTest.cls/.cls-meta.xml
│   ├── ServiceOverviewControllerTest.cls/.cls-meta.xml
│   └── TeamPerformancePortfolioControllerTest.cls/.cls-meta.xml
└── lwc/
    ├── portfolioOverview/
    │   ├── portfolioOverview.html
    │   ├── portfolioOverview.js
    │   ├── portfolioOverview.css
    │   └── portfolioOverview.js-meta.xml
    ├── atRiskAccounts/
    │   ├── atRiskAccounts.html
    │   ├── atRiskAccounts.js
    │   ├── atRiskAccounts.css
    │   └── atRiskAccounts.js-meta.xml
    ├── dealPipeline/
    │   ├── dealPipeline.html
    │   ├── dealPipeline.js
    │   ├── dealPipeline.css
    │   └── dealPipeline.js-meta.xml
    ├── serviceOverview/
    │   ├── serviceOverview.html
    │   ├── serviceOverview.js
    │   ├── serviceOverview.css
    │   └── serviceOverview.js-meta.xml
    └── teamPerformance/
        ├── teamPerformance.html
        ├── teamPerformance.js
        ├── teamPerformance.css
        └── teamPerformance.js-meta.xml
```

## Overview

### 📊 The Executive's Morning Routine: A Use Case Story

**The Challenge**: It's Monday morning at 8:00 AM. Sarah, VP of Sales and Service, has 15 minutes before her first meeting to understand the health of her entire business.

**Traditional Approach**: Jump between multiple reports, dashboards, and spreadsheets → 45+ minutes of fragmented data

**Command Center Approach**: One unified app → Complete business intelligence in 15 minutes

---

### 🎯 Tab 1: Portfolio Overview
**"What's the state of my business right now?"**

Sarah opens the app and instantly sees a **2x2 grid of health cards** with circular gauges:

```
┌─────────────────────────┬─────────────────────────┐
│  Account Health: 78%    │  Pipeline Health: 62%   │
│  🟢 Good                 │  🟡 Moderate ⚠️         │
│  247 Total Accounts     │  $2.4M Pipeline Value   │
└─────────────────────────┴─────────────────────────┘
┌─────────────────────────┬─────────────────────────┐
│  Service Health: 85%    │  Team Performance: 58%  │
│  🟢 Excellent            │  🟡 Moderate ⚠️         │
│  47 Cases, 2.8d Avg     │  5 Reps, 68% Win Rate   │
└─────────────────────────┴─────────────────────────┘
```

**Key Insights**:
- ✅ Service is performing well (85%)
- ⚠️ Pipeline needs attention (62% - yellow flag)
- ⚠️ Team struggling (58% - may need coaching)

**Time Filter**: Toggle between 30/60/90 days to spot trends

---

### 🚨 Tab 2: At-Risk Accounts
**"Which accounts are in trouble and why?"**

That moderate pipeline score triggers concern. Sarah clicks to **At-Risk Accounts** and sees:

**Top 10 Accounts with Warning Signs**:

```
┌──────────────────────────────────────────────────────┐
│ 🔴 Global Industries          Health: 23 (Critical) │
│ Last Contact: 45 days ago                           │
│ Open Opportunities: 1 (Dark)   Open Cases: 3        │
│                                                      │
│ 💡 Recommended Action:                               │
│ "Schedule executive review call immediately"        │
│                                                      │
│ [View Full Health Analysis →]                       │
└──────────────────────────────────────────────────────┘
```

**What Sarah Learns**:
- "Global Industries" is critical: no engagement in 45 days
- Their opportunity went dark + 3 open support issues
- **Action**: Add task to reach out personally

---

### 💼 Tab 3: Deal Pipeline
**"Which deals need intervention this week?"**

Sarah needs to understand her pipeline health. The **Deal Pipeline** tab shows:

**Filterable Opportunity Table**:
- Filter: "Proposal/Price Quote" stage
- Sort: Health Score (ascending) → Surfaces troubled deals

```
┌───────────────────────┬──────────┬────────────┬──────────┐
│ Opportunity           │ Amount   │ Close Date │ Health   │
├───────────────────────┼──────────┼────────────┼──────────┤
│ Global Industries ERP │ $450,000 │ Dec 15     │ 🔴 At Risk│
│ (No update in 12 days)│          │ (2 weeks)  │ Score: 34│
├───────────────────────┼──────────┼────────────┼──────────┤
│ Tech Solutions Cloud  │ $220,000 │ Dec 20     │ 🟡 Moderate│
│ (Stalled - competitor)│          │ (3 weeks)  │ Score: 58│
└───────────────────────┴──────────┴────────────┴──────────┘
```

**Pipeline Metrics** (Top Summary):
- 💰 $2.4M Total Pipeline Value
- 📊 68% Overall Health Score
- 🎯 23 Open Opportunities

**Action**: Note to ask AE about the $450K deal in today's 1:1

---

### 🛠️ Tab 4: Service Overview
**"Is service under control? Any fires to put out?"**

Quick sanity check before the meeting. **Service Overview** shows:

**Service Metrics Dashboard**:
```
┌─────────────────┬─────────────────┬─────────────────┐
│ Total Cases: 47 │ High Priority:8 │ Avg Time: 2.8d  │
│                 │                 │ (Under 3d SLA ✓)│
└─────────────────┴─────────────────┴─────────────────┘
│ SLA Compliance: 89% (Good, but could improve)       │
└───────────────────────────────────────────────────────┘
```

**High-Priority Case Cards** (Open >48 hours):
```
┌──────────────────────────────────────────────────────┐
│ Case #00432 - Global Industries                     │
│ Integration Error - Open 3 days                     │
│ Priority: High | Owner: Support Team                │
└──────────────────────────────────────────────────────┘
┌──────────────────────────────────────────────────────┐
│ Case #00441 - Global Industries                     │
│ Login Issues - Open 2 days                          │
│ Priority: High | Owner: Support Team                │
└──────────────────────────────────────────────────────┘
```

**💡 Pattern Recognition**: 2 cases for "Global Industries" (the same at-risk account!)
- **Action**: Forward to service manager - prioritize this customer

---

### 👥 Tab 5: Team Performance
**"Who's crushing it? Who needs coaching?"**

Final check on team accountability. **Team Performance** shows:

**Top 5 Rep Leaderboard** (Ranked by Composite Score):

```
┌──────────────────────────────────────────────────────┐
│ 1. 👤 Marcus Thompson          Score: 94 (🟢 Excellent)│
│    Activities: 23 | Deals: 5 | Revenue: $780K       │
│    Win Rate: 38% | Status: Top Performer            │
└──────────────────────────────────────────────────────┘
┌──────────────────────────────────────────────────────┐
│ 2. 👤 Jennifer Lee             Score: 87 (🟢 Excellent)│
│    Activities: 19 | Deals: 4 | Revenue: $620K       │
│    Win Rate: 33% | Status: Strong Performer         │
└──────────────────────────────────────────────────────┘
        ...
┌──────────────────────────────────────────────────────┐
│ 5. 👤 Jessica Wong             Score: 52 (🔴 At Risk) │
│    Activities: 8 | Deals: 0 | Revenue: $0           │
│    Win Rate: 0% | Status: Needs Coaching            │
└──────────────────────────────────────────────────────┘
```

**Actions**:
- ✅ Recognize Marcus in team meeting
- ⚠️ Add Jessica to coaching list for this week's 1:1

---

### ✨ Decision Made: 8:15 AM

**Complete Business Picture in 15 Minutes**:

✅ **Accounts**: Global Industries is critical (at-risk + service issues)  
✅ **Deals**: $450K opportunity needs immediate attention  
✅ **Service**: 89% SLA compliance, 2 cases need prioritization  
✅ **Team**: Marcus excelling, Jessica needs coaching  

**Result**: Sarah walks into her 8:30 meeting prepared, confident, and armed with **data-driven priorities** for the week.

---

### 💪 The Power of Command Center

**Before**: 45+ minutes jumping between 8 different reports  
**After**: 15 minutes, one unified app, complete intelligence  

**Transform scattered data into actionable executive decisions.**

## Contents

### Lightning App
- `Sales_and_Service_Command_Center.app-meta.xml` - Main Lightning App definition

### Custom Tabs (5)
- `Portfolio_Overview.tab-meta.xml`
- `At_Risk_Accounts.tab-meta.xml`
- `Deal_Pipeline.tab-meta.xml`
- `Service_Overview.tab-meta.xml`
- `Team_Performance.tab-meta.xml`

### Flexipages (5)
- `Portfolio_Overview.flexipage-meta.xml`
- `At_Risk_Accounts.flexipage-meta.xml`
- `Deal_Pipeline.flexipage-meta.xml`
- `Service_Overview.flexipage-meta.xml`
- `Team_Performance.flexipage-meta.xml`

### Apex Classes (11 controllers + 6 test classes)

**Controllers:**
- `PortfolioHealthController.cls` - Aggregates health across all areas
- `PortfolioHealthUtils.cls` - Shared utility functions
- `PortfolioOverviewData.cls` - Data container for portfolio overview
- `AtRiskAccountsController.cls` - Top 10 at-risk accounts
- `AtRiskAccountData.cls` - Data container for at-risk accounts
- `PipelineDashboardController.cls` - Pipeline deals with filtering
- `PipelineDealData.cls` - Data container for pipeline deals
- `ServiceOverviewController.cls` - Case metrics and health
- `ServiceOverviewData.cls` - Data container for service overview
- `TeamPerformancePortfolioController.cls` - Rep leaderboard
- `TeamRepData.cls` - Data container for team performance

**Test Classes:**
- `PortfolioHealthControllerTest.cls`
- `PortfolioHealthUtilsTest.cls`
- `AtRiskAccountsControllerTest.cls`
- `PipelineDashboardControllerTest.cls`
- `ServiceOverviewControllerTest.cls`
- `TeamPerformancePortfolioControllerTest.cls`

### Lightning Web Components (5)

**Tab 1: Portfolio Overview**
- `portfolioOverview/` - 2x2 grid of aggregate health cards with circular gauges

**Tab 2: At-Risk Accounts**
- `atRiskAccounts/` - 2-column grid of mini health cards for at-risk accounts

**Tab 3: Deal Pipeline**
- `dealPipeline/` - Filterable data table of all open opportunities

**Tab 4: Service Overview**
- `serviceOverview/` - Service metrics and high-priority case alerts

**Tab 5: Team Performance**
- `teamPerformance/` - Top 5 rep performance cards with scores

## Features

- **Date Range Filtering**: 30/60/90 days across all tabs
- **Color-Coded Health Badges**: Excellent, Good, Moderate, At Risk, Critical
- **Circular Progress Gauges**: Visual health score indicators
- **Bulkified Queries**: Optimized to avoid governor limits
- **Responsive Design**: Works on desktop and tablet
- **Navigation**: Links to detailed records and between tabs

## Key Metrics

### Portfolio Overview
- Total Accounts Health (aggregate score)
- Pipeline Health (total pipeline value, revenue)
- Service Health (case volume, resolution time)
- Team Performance (rep activity, win rates)

### At-Risk Accounts
- Top 10 accounts with health status "At Risk" or "Critical"
- Recommended actions for each account
- Quick links to full health analysis

### Deal Pipeline
- All open opportunities with health scores
- Filter by stage
- Sort by health, close date, amount

### Service Overview
- Total cases, high priority count
- Average resolution time
- SLA compliance
- High-priority case cards

### Team Performance
- Top 5 performers ranked by score
- Activity counts, deals won, revenue, win rate
- User profile photos
- Performance status badges

## Deployment

To deploy this package to a Salesforce org:

```bash
# Deploy all components
sf project deploy start --source-dir portfolioHealthApp --target-org YOUR_ORG_ALIAS

# Or deploy specific metadata types
sf project deploy start --source-dir portfolioHealthApp/classes --target-org YOUR_ORG_ALIAS
sf project deploy start --source-dir portfolioHealthApp/lwc --target-org YOUR_ORG_ALIAS
```

## Post-Deployment Configuration

1. **Assign App to Profile**:
   - Setup → App Manager → "Sales & Service Command Center"
   - Edit → User Profiles → Add your profile

2. **Set Tab Visibility**:
   - Setup → Profiles → Your Profile
   - Custom Tab Settings → Set all 5 tabs to "Default On"

3. **Access the App**:
   - App Launcher → Search for "Sales & Service Command Center"

## File Count Summary

- **Total Files**: 64
  - Apex Classes: 22 files (11 classes + 11 meta.xml)
  - Test Classes: 12 files (6 classes + 6 meta.xml)
  - LWC Components: 20 files (5 components × 4 files each)
  - Flexipages: 5 files
  - Tabs: 5 files
  - Applications: 1 file
  - README: 1 file

## Version

Created: December 2024
Salesforce API Version: 62.0

