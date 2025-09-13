#!/bin/bash

# Simple error analysis for MT5 logs
WINE_PREFIX="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5"
MT5_BASE="$WINE_PREFIX/drive_c/Program Files/MetaTrader 5"

echo "🔍 Searching for Errors in Recent MT5 Logs"
echo "==========================================="

# Define log files to check
LOG_FILES=(
    "$MT5_BASE/MQL5/Logs/20250809.log"
    "$MT5_BASE/logs/20250809.log"
    "$MT5_BASE/Tester/logs/20250809.log"
)

for logfile in "${LOG_FILES[@]}"; do
    if [ -f "$logfile" ]; then
        echo ""
        echo "📄 Checking: $(basename "$logfile")"
        echo "----------------------------"
        
        # Check for errors
        echo "🚨 ERRORS:"
        grep -i "error" "$logfile" 2>/dev/null | head -5 | while read line; do
            echo "❌ $line"
        done
        
        # Check for warnings
        echo ""
        echo "⚠️  WARNINGS:"
        grep -i "warning" "$logfile" 2>/dev/null | head -5 | while read line; do
            echo "⚠️  $line"
        done
        
        # Check for SwarmIntelligence mentions
        echo ""
        echo "🤖 SWARM EA ACTIVITY:"
        grep -i "swarm\|expert" "$logfile" 2>/dev/null | head -5 | while read line; do
            echo "🔸 $line"
        done
        
        # Check for trading activity
        echo ""
        echo "💰 TRADING ACTIVITY:"
        grep -i "order\|trade\|buy\|sell\|volume\|invalid" "$logfile" 2>/dev/null | head -5 | while read line; do
            echo "💱 $line"
        done
        
        echo ""
        echo "----------------------------------------"
    else
        echo "❌ Log file not found: $logfile"
    fi
done

echo ""
echo "✅ Analysis Complete"
