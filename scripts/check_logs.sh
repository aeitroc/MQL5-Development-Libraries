#!/bin/bash

# Script to check MT5 logs for errors and backtesting results
clear

WINE_PREFIX="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5"
MT5_BASE="$WINE_PREFIX/drive_c/Program Files/MetaTrader 5"

echo "🔍 MT5 Log Analysis for SwarmIntelligenceTrading EA"
echo "=================================================="

# Check if EA compiled successfully
EA_FILE="$MT5_BASE/MQL5/Experts/_kiro/Swarm_Intelligence_Trading/SwarmIntelligenceTrading.ex5"
if [ -f "$EA_FILE" ]; then
    EA_TIME=$(stat -f "%Sm" -t "%Y-%m-%d %H:%M:%S" "$EA_FILE")
    EA_SIZE=$(stat -f "%z" "$EA_FILE")
    echo "✅ EA Compiled: $EA_TIME (Size: $EA_SIZE bytes)"
else
    echo "❌ EA not found or not compiled"
    exit 1
fi

echo ""
echo "📁 Available Log Directories:"
echo "----------------------------"
find "$MT5_BASE" -type d -name "*log*" | head -10

echo ""
echo "📄 Recent Log Files:"
echo "-------------------"
find "$MT5_BASE" -name "*.log" -newer "$EA_FILE" 2>/dev/null | while read logfile; do
    echo "📝 $logfile"
    if [ -s "$logfile" ]; then
        echo "   Size: $(stat -f "%z" "$logfile") bytes"
        echo "   Modified: $(stat -f "%Sm" -t "%Y-%m-%d %H:%M:%S" "$logfile")"
    else
        echo "   (Empty)"
    fi
done

echo ""
echo "🚨 Checking for Recent Errors:"
echo "-----------------------------"
# Check various log locations for errors
LOG_DIRS=(
    "$MT5_BASE/logs"
    "$MT5_BASE/MQL5/Logs"
    "$MT5_BASE/Tester/logs"
    "$MT5_BASE/Tester/Agent-127.0.0.1-3000/logs"
)

for log_dir in "${LOG_DIRS[@]}"; do
    if [ -d "$log_dir" ]; then
        echo "Checking: $log_dir"
        find "$log_dir" -name "*.log" -newer "$EA_FILE" 2>/dev/null | while read logfile; do
            if [ -s "$logfile" ]; then
                echo "  📄 $(basename "$logfile"):"
                # Look for errors, warnings, and trading activity
                grep -i "error\|warning\|invalid\|failed\|SwarmIntelligence" "$logfile" 2>/dev/null | head -5 | while read line; do
                    echo "    🔸 $line"
                done
            fi
        done
    fi
done

echo ""
echo "💡 To run a manual backtest:"
echo "----------------------------"
echo "wine \"C:\\Program Files\\MetaTrader 5\\terminal64.exe\" /portable"
echo ""
echo "Then in MT5:"
echo "1. Open Strategy Tester (Ctrl+R)"
echo "2. Select SwarmIntelligenceTrading EA"
echo "3. Configure test parameters"
echo "4. Run test and check the results"
