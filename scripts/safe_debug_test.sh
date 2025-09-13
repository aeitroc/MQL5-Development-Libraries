#!/bin/bash

echo "🛡️ SAFE Debug Test - Preserves Login Config"
echo "==========================================="

# Set Wine environment
WINE_PREFIX="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5"
export WINEPREFIX="$WINE_PREFIX"
export WINEDEBUG=-all

MT5_PATH="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5/drive_c/Program Files/MetaTrader 5"

cd "$MT5_PATH"

# Create a unique run identifier to avoid conflicts
RUN_ID=$(date +%s)
echo "🆔 Run ID: $RUN_ID"

# NO CLEANUP - Let's preserve all existing data
echo "⚠️  Skipping cleanup to preserve login configurations..."

# Start MT5 with backtest - using a dedicated test profile
echo "🚀 Starting MT5 with preserved settings..."

wine terminal64.exe /portable \
    /expert:SwarmIntelligenceTrading \
    /expertpath:"Experts\\_kiro\\Swarm_Intelligence_Trading\\" \
    /symbol:EURUSD /period:M5 \
    /from:2025.01.06 /to:2025.01.07 \
    /deposit:1000 /currency:USD \
    /optimization:0 /visual:0 /startup &

MT5_PID=$!
echo "🎯 MT5 PID: $MT5_PID"

# Monitor for logs for 15 seconds
echo "📊 Monitoring for 15 seconds..."
for i in {1..15}; do
    sleep 1
    echo -n "⏱️  Second $i..."
    
    # Check for any new EA logs without deleting anything
    if find . -name "*.log" -newer /tmp/safe_test_start_${RUN_ID} 2>/dev/null | head -1 | grep -q log; then
        echo " ✅ Logs detected!"
    else
        echo ""
    fi
done

# Gentle shutdown
echo "🛑 Shutting down MT5..."
kill $MT5_PID 2>/dev/null

echo "✅ Safe test completed - All configs preserved!"
echo "📁 Check logs manually in Tester directories"
