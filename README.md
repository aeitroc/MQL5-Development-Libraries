# MQL5 Development Libraries

This repository contains a collection of MQL5 libraries for developing trading robots and indicators.

## Table of Contents

- [MQL5 Development Libraries](#mql5-development-libraries)
  - [Table of Contents](#table-of-contents)
  - [Overview](#overview)
  - [Core Libraries](#core-libraries)
  - [Widgets](#widgets)
  - [Scripts](#scripts)
  - [Installation](#installation)
  - [Usage](#usage)
  - [Contributing](#contributing)
  - [License](#license)

## Overview

This project provides a set of reusable MQL5 modules to accelerate the development of automated trading systems. The libraries are organized into `Core` functionalities and `Widgets` for graphical interface elements.

## Core Libraries

The `Core` directory contains the core components of the MQL5 framework, including the main dashboard controller and the EA protection system.

- **`Dashboard.mqh`**: This file provides a `DashboardManager` class, which is a high-level interface for creating and managing a dashboard on the trading chart.
- **`EAProtection.mqh`**: This file implements an `EAProtection` class that provides a system for protecting Expert Advisors (EAs) with features like account type restriction, expiration date, and broker restriction.
- **`main.mqh`**: This file contains the `MainDashboard` class, which is the core controller for the dashboard. It manages the different widgets and handles their initialization, updates, and events.

## Widgets

The `Widgets` directory includes various UI components that can be added to the trading dashboard.

- **`ATRWidget.mqh`**: This widget displays the Average True Range (ATR) for a list of symbols, as well as the calculated stop loss and take profit levels based on the ATR.
- **`ChartWidget.mqh`**: This widget displays price information for the current symbol, including the current price, daily high/low, spread, and daily change.
- **`ClockWidget.mqh`**: This widget displays the current time and the active trading session on the dashboard.
- **`CorrelationWidget.mqh`**: This widget displays a correlation matrix for a list of symbols.
- **`WidgetBase.mqh`**: This file defines the `WidgetBase` class, which serves as the base class for all other widgets. It provides common properties and methods for all widgets.

## Scripts

The `scripts` directory contains utility scripts for testing, and analysis.

- **`analyze_errors.sh`**: Analyzes error logs.
- **`backtest_ea.sh`**: Runs backtests on an Expert Advisor.
- **`backtest_silent.sh`**: Runs backtests in silent mode.
- **`check_logs.sh`**: Checks log files for specific patterns.
- **`compile_mql5.sh`**: Compiles MQL5 source code.
- **`debug_test.sh`**: Runs a debug test.
- **`detailed_anomaly_check.sh`**: Performs a detailed check for anomalies.
- **`safe_debug_test.sh`**: Runs a safe debug test.
- **`status_report.sh`**: Generates a status report.
- **`test_simple.sh`**: Runs a simple test.
- **`test_timeframes.sh`**: Tests across multiple timeframes.
- **`verify_fixes.sh`**: Verifies bug fixes.

## Installation

To use these libraries, clone the repository and include the necessary files in your MQL5 project.

```bash
git clone https://github.com/your-username/MQL5-Development-Libraries.git
```

## Usage

Detailed usage instructions and examples will be provided in the documentation for each module.

## Contributing

Contributions are welcome. Please open an issue or submit a pull request.

## License

This project is licensed under the MIT License.