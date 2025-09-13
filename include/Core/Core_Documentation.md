### Folder Overview

- **Folder name and path**: `include/Core/`
- **Primary purpose and category**: Core Library Files
- **Brief description of contents**: This folder contains the core components of the MQL5 framework, including the main dashboard controller and the EA protection system.

### Folder Hierarchy

```
📁 Core
├── 📄 Dashboard.mqh
├── 📄 EAProtection.mqh
└── 📄 main.mqh
```

### Subfolder Details

This folder has no subfolders.

### File Analysis

- **Filename**: `Dashboard.mqh`
- **Type**: `.mqh`
- **Category**: Library
- **Purpose**: This file provides a `DashboardManager` class, which is a high-level interface for creating and managing a dashboard on the trading chart.
- **Key Functions/Classes**: `DashboardManager`
- **Dependencies**: `main.mqh`
- **Usage Context**: This file should be included in EAs that need to display a dashboard.

- **Filename**: `EAProtection.mqh`
- **Type**: `.mqh`
- **Category**: Library
- **Purpose**: This file implements an `EAProtection` class that provides a system for protecting Expert Advisors (EAs) with features like account type restriction, expiration date, and broker restriction.
- **Key Functions/Classes**: `EAProtection`
- **Dependencies**: None
- **Usage Context**: This file should be included in commercial EAs that need to be protected from unauthorized use.

- **Filename**: `main.mqh`
- **Type**: `.mqh`
- **Category**: Library
- **Purpose**: This file contains the `MainDashboard` class, which is the core controller for the dashboard. It manages the different widgets and handles their initialization, updates, and events.
- **Key Functions/Classes**: `MainDashboard`
- **Dependencies**: `../Widgets/WidgetBase.mqh`, `../Widgets/ClockWidget.mqh`, `../Widgets/ChartWidget.mqh`, `../Widgets/CorrelationWidget.mqh`, `../Utils/DataFetcher.mqh`
- **Usage Context**: This file is used by `Dashboard.mqh` to create and manage the dashboard.

### EA Development Guide

- **How this folder helps in EA creation**: This folder provides the core components for building EAs with a graphical user interface and a licensing system.
- **Quick reference guide**: When you need to create a dashboard or protect your EA, use the classes in this folder.
- **Integration tips**: Include `Dashboard.mqh` in your EA to easily create and manage a dashboard. Use the `EAProtection` class to add licensing features to your EA.
- **Common use cases**: Building commercial EAs with a professional user interface and strong copy protection.

### Search Tags

#core-library #dashboard #GUI #EA-protection #licensing
