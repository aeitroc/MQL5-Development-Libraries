#!/bin/bash

# Anomaly analysis using available log files
WINE_PREFIX="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5"
MT5_BASE="$WINE_PREFIX/drive_c/Program Files/MetaTrader 5"

echo "🔍 ANOMALY ANALYSIS - ORDER FLOODING & MASS ORDERS"
echo "=================================================="

# Check each available log file
LOG_FILES=(
    "$MT5_BASE/MQL5/Logs/20250809.log"
    "$MT5_BASE/Tester/logs/20250809.log"
    "$MT5_BASE/logs/20250809.log"
)

for logfile in "${LOG_FILES[@]}"; do
    if [ -f "$logfile" ]; then
        echo ""
        echo "📄 ANALYZING: $(basename $(dirname "$logfile"))/$(basename "$logfile")"
        echo "========================================"
        
        # Check for CTrade orders
        ORDER_COUNT=$(grep -c "CTrade::OrderSend\|OrderSend" "$logfile" 2>/dev/null || echo "0")
        echo "📊 Total Orders Found: $ORDER_COUNT"
        
        if [ "$ORDER_COUNT" -gt 0 ]; then
            echo ""
            echo "⏱️ ORDER TIMING ANALYSIS:"
            echo "-------------------------"
            # Look for orders and their timestamps
            grep "CTrade::OrderSend\|OrderSend" "$logfile" 2>/dev/null | head -10 | while read line; do
                echo "🔸 $line"
            done
            
            echo ""
            echo "🚨 SAME-SECOND ORDER COUNT:"
            echo "----------------------------"
            # Extract timestamps and count orders per second
            grep "CTrade::OrderSend\|OrderSend" "$logfile" 2>/dev/null | \
                awk '{print $4}' | \
                sed 's/\.[0-9]*$//' | \
                sort | uniq -c | \
                awk '$1 > 1 {print "⚠️ " $1 " orders in second " $2}' | head -5
            
            echo ""
            echo "📈 VOLUME ANALYSIS:"
            echo "-------------------"
            # Extract volumes from orders
            grep "CTrade::OrderSend\|market.*[0-9]" "$logfile" 2>/dev/null | \
                grep -o "[0-9]\+\.[0-9]\+" | sort | uniq -c | sort -nr | head -5 | \
                while read count volume; do
                    echo "📊 Volume $volume used $count times"
                done
                
            echo ""
            echo "🤖 AGENT ACTIVITY:"
            echo "------------------"
            # Look for agent mentions
            grep -i "agent\|swarm" "$logfile" 2>/dev/null | head -5 | while read line; do
                echo "🔸 $line"
            done
        fi
        
        echo ""
        echo "⚠️ WARNINGS & ERRORS:"
        echo "---------------------"
        # Check for warnings
        WARNINGS=$(grep -i "warning\|error\|invalid" "$logfile" 2>/dev/null | wc -l | tr -d ' ')
        echo "Total warnings/errors: $WARNINGS"
        
        if [ "$WARNINGS" -gt 0 ]; then
            grep -i "warning\|error\|invalid" "$logfile" 2>/dev/null | head -3 | while read line; do
                echo "⚠️ $line"
            done
        fi
        
        echo ""
        echo "💰 TRADING ACTIVITY SUMMARY:"
        echo "-----------------------------"
        BUY_COUNT=$(grep -c "buy.*EURUSD\|market buy" "$logfile" 2>/dev/null || echo "0")
        SELL_COUNT=$(grep -c "sell.*EURUSD\|market sell" "$logfile" 2>/dev/null || echo "0")
        echo "🟢 Buy orders: $BUY_COUNT"
        echo "🔴 Sell orders: $SELL_COUNT"
        
        if [ "$BUY_COUNT" -gt 0 ] || [ "$SELL_COUNT" -gt 0 ]; then
            TOTAL_TRADES=$((BUY_COUNT + SELL_COUNT))
            echo "📊 Total trades: $TOTAL_TRADES"
            
            # Check for potential over-trading
            if [ "$TOTAL_TRADES" -gt 100 ]; then
                echo "🚨 HIGH TRADING ACTIVITY DETECTED: $TOTAL_TRADES trades"
            fi
        fi
        
    else
        echo "❌ Log file not found: $logfile"
    fi
done

echo ""
echo "🔍 ANOMALY DETECTION SUMMARY:"
echo "============================="
echo "Look for the following red flags:"
echo "• ⚠️ More than 10 orders in the same second"
echo "• 🚨 High trading activity (>100 trades in short period)"
echo "• ⚠️ Repeated warning messages about invalid volumes"
echo "• 📊 Unusual volume patterns (all same size or erratic)"
echo "• 🤖 Evidence of agent malfunction or infinite loops"
