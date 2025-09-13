### Folder Overview

- **Folder name and path**: `include/Widgets/`
- **Primary purpose and category**: Dashboard Widgets
- **Brief description of contents**: This folder contains the UI components of the dashboard, such as the clock widget, the chart widget, and the ATR widget.

### Folder Hierarchy

```
📁 Widgets
├── 📄 ATRWidget.mqh
├── 📄 ChartWidget.mqh
├── 📄 ClockWidget.mqh
├── 📄 CorrelationWidget.mqh
└── 📄 WidgetBase.mqh
```

### Subfolder Details

This folder has no subfolders.

### File Analysis

- **Filename**: `WidgetBase.mqh`
- **Type**: `.mqh`
- **Category**: Library
- **Purpose**: This file defines the `WidgetBase` class, which serves as the base class for all other widgets. It provides common properties and methods for all widgets.
- **Key Functions/Classes**: `WidgetBase`
- **Dependencies**: None
- **Usage Context**: This file is used as a base class for creating new widgets.

- **Filename**: `ClockWidget.mqh`
- **Type**: `.mqh`
- **Category**: Widget
- **Purpose**: This widget displays the current time and the active trading session on the dashboard.
- **Key Functions/Classes**: `ClockWidget`
- **Dependencies**: `WidgetBase.mqh`
- **Usage Context**: This widget can be used to display time-related information on the dashboard.

- **Filename**: `ChartWidget.mqh`
- **Type**: `.mqh`
- **Category**: Widget
- **Purpose**: This widget displays price information for the current symbol, including the current price, daily high/low, spread, and daily change.
- **Key Functions/Classes**: `ChartWidget`
- **Dependencies**: `WidgetBase.mqh`
- **Usage Context**: This widget can be used to display price information on the dashboard.

- **Filename**: `ATRWidget.mqh`
- **Type**: `.mqh`
- **Category**: Widget
- **Purpose**: This widget displays the Average True Range (ATR) for a list of symbols, as well as the calculated stop loss and take profit levels based on the ATR.
- **Key Functions/Classes**: `ATRWidget`
- **Dependencies**: `WidgetBase.mqh`, `../Utils/Risk.mqh`
- **Usage Context**: This widget is useful for traders who use the ATR to manage their risk.

- **Filename**: `CorrelationWidget.mqh`
- **Type**: `.mqh`
- **Category**: Widget
- **Purpose**: This widget displays a correlation matrix for a list of symbols.
- **Key Functions/Classes**: `CorrelationWidget`
- **Dependencies**: `WidgetBase.mqh`, `../Utils/CorrelationEngine.mqh`
- **Usage Context**: This widget is useful for traders who use correlation to find trading opportunities.

### EA Development Guide

- **How this folder helps in EA creation**: This folder provides a set of ready-to-use widgets that can be used to build a custom dashboard for an EA. By using these widgets, developers can easily create a professional-looking and informative user interface for their EAs.
- **Quick reference guide**: When you need to display a specific type of information on your dashboard (e.g., time, price, ATR, correlation), you can use one of the widgets in this folder.
- **Integration tips**: You can use the `MainDashboard` class in `include/Core/main.mqh` to easily add and manage the widgets in this folder.
- **Common use cases**: Building EAs with a graphical user interface that displays real-time market data and other relevant information.

### Search Tags

#widget #GUI #dashboard #UI #ATR #chart #clock #correlation
