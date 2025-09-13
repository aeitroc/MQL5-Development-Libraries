#!/bin/bash

# Quick Anomaly Verification Script
# Tests if the fixes are working properly

echo "🔍 SwarmIntelligenceTrading Anomaly Verification"
echo "================================================"

# Function to check log for order flooding
check_order_flooding() {
    local log_file="$1"
    echo "📊 Analyzing order timing in: $log_file"
    
    if [ ! -f "$log_file" ]; then
        echo "❌ Log file not found: $log_file"
        return 1
    fi
    
    # Extract order timestamps and check for clustering
    grep -E "(opened BUY|opened SELL)" "$log_file" | \
    awk '{print $1, $2}' | \
    while read -r date time; do
        # Convert to seconds for timing analysis
        seconds=$(echo "$time" | cut -d'.' -f1 | tr ':' ' ' | awk '{print $1*3600 + $2*60 + $3}')
        millisec=$(echo "$time" | cut -d'.' -f2)
        echo "${seconds}.${millisec}"
    done | sort -n > /tmp/order_times.txt
    
    # Check for orders within 500ms
    local flooding_detected=false
    local line_count=$(wc -l < /tmp/order_times.txt)
    
    if [ "$line_count" -gt 1 ]; then
        for i in $(seq 2 $line_count); do
            prev_time=$(sed -n "$((i-1))p" /tmp/order_times.txt)
            curr_time=$(sed -n "${i}p" /tmp/order_times.txt)
            
            if [ -n "$prev_time" ] && [ -n "$curr_time" ]; then
                diff=$(echo "$curr_time - $prev_time" | bc -l 2>/dev/null || echo "0")
                if [ "$(echo "$diff < 0.5" | bc -l 2>/dev/null)" = "1" ]; then
                    echo "⚠️  Order clustering detected: ${diff}s gap"
                    flooding_detected=true
                fi
            fi
        done
    fi
    
    if [ "$flooding_detected" = false ]; then
        echo "✅ No order flooding detected"
    fi
    
    rm -f /tmp/order_times.txt
}

# Function to check for diverse SL/TP levels
check_sl_tp_diversity() {
    local log_file="$1"
    echo "📈 Checking SL/TP diversity in: $log_file"
    
    if [ ! -f "$log_file" ]; then
        echo "❌ Log file not found: $log_file"
        return 1
    fi
    
    # Extract unique SL/TP combinations
    local unique_sl=$(grep -E "SL=" "$log_file" | sed 's/.*SL=\([0-9.]*\).*/\1/' | sort -u | wc -l)
    local unique_tp=$(grep -E "TP=" "$log_file" | sed 's/.*TP=\([0-9.]*\).*/\1/' | sort -u | wc -l)
    
    echo "📊 Unique SL levels found: $unique_sl"
    echo "📊 Unique TP levels found: $unique_tp"
    
    if [ "$unique_sl" -gt 1 ] && [ "$unique_tp" -gt 1 ]; then
        echo "✅ Good SL/TP diversity detected"
    else
        echo "⚠️  Limited SL/TP diversity - may indicate clustering"
    fi
}

# Function to check agent initialization
check_agent_initialization() {
    local log_file="$1"
    echo "🤖 Checking agent initialization diversity in: $log_file"
    
    if [ ! -f "$log_file" ]; then
        echo "❌ Log file not found: $log_file"
        return 1
    fi
    
    # Check for agent initialization messages
    local init_count=$(grep -c "initialized with" "$log_file")
    local unique_risk=$(grep "Risk:" "$log_file" | sed 's/.*Risk: \([0-9.]*\).*/\1/' | sort -u | wc -l)
    
    echo "📊 Agent initializations found: $init_count"
    echo "📊 Unique risk levels: $unique_risk"
    
    if [ "$unique_risk" -gt 1 ]; then
        echo "✅ Agent diversity confirmed"
    else
        echo "⚠️  Agents may still be using identical parameters"
    fi
}

# Main verification
echo "🔍 Starting verification..."

# Check latest log files in both possible locations
LOG_DIR="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5/drive_c/Program Files/MetaTrader 5/MQL5/Files"
LOGS_DIR="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5/drive_c/Program Files/MetaTrader 5/Logs"

# Check both locations for log files
LATEST_LOG=$(find "$LOG_DIR" "$LOGS_DIR" -name "*.log" -type f 2>/dev/null | xargs ls -t 2>/dev/null | head -1)

if [ -n "$LATEST_LOG" ]; then
    echo "📋 Analyzing: $LATEST_LOG"
    check_order_flooding "$LATEST_LOG"
    echo ""
    check_sl_tp_diversity "$LATEST_LOG"
    echo ""
    check_agent_initialization "$LATEST_LOG"
else
    echo "❌ No log files found in $LOG_DIR or $LOGS_DIR"
    echo "💡 Run a backtest first to generate logs"
    
    # Show what files are available
    echo "📁 Available in Files:"
    ls -la "$LOG_DIR" 2>/dev/null | head -5
    echo "📁 Available in Logs:"
    ls -la "$LOGS_DIR" 2>/dev/null | head -5
fi

echo ""
echo "🏁 Verification complete"
echo "💡 For detailed analysis, check: ANOMALY_FIXES_IMPLEMENTED.md"
