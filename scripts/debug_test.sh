#!/bin/bash
# Direct debug test to see EA output

WINE_PATH="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5"
MT5_PATH="$WINE_PATH/drive_c/Program Files/MetaTrader 5"

echo "🔍 Direct Debug Test: SwarmIntelligenceTrading"
echo "📍 Running short backtest with logging..."

cd "$MT5_PATH"

# Clean ONLY agent log directories (safer approach)
find Tester -name "Agent-*" -type d -exec rm -rf {} + 2>/dev/null || true
# Alternative: Clean only specific log files instead of entire directories
# rm -f Tester/Agent-*/logs/*.log 2>/dev/null || true

# Start MT5 with backtest - shorter period for debugging
wine terminal64.exe /portable /profile:Tester \
    /expert:SwarmIntelligenceTrading \
    /expertpath:"Experts\\_kiro\\Swarm_Intelligence_Trading\\" \
    /symbol:EURUSD /period:M5 \
    /from:2025.01.06 /to:2025.01.07 \
    /model:0 /optimization:0 /visual:0 \
    /report:"DebugTest" /config:Tester &

MT5_PID=$!
echo "🔄 MT5 started with PID: $MT5_PID"

# Wait for initialization
sleep 3

# Monitor logs for 15 seconds
echo "📊 Monitoring for 15 seconds..."
for i in {1..15}; do
    echo "⏱️  Second $i..."
    
    # Check for any new agent logs
    if [ -d "Tester/Agent-127.0.0.1-3000/logs" ]; then
        LATEST_LOG=$(find Tester/Agent-127.0.0.1-3000/logs -name "*.log" -type f -exec ls -t {} + | head -1)
        if [ -n "$LATEST_LOG" ]; then
            echo "📋 Found agent log: $LATEST_LOG"
            tail -20 "$LATEST_LOG" | grep -E "(DEBUG|OnTick|Swarm|Error|Failed)" | tail -5
        fi
    fi
    
    sleep 1
done

# Kill MT5
echo "⏹️  Stopping MT5..."
kill $MT5_PID 2>/dev/null || true
sleep 3

# Final log check
echo "📋 Final log analysis..."
if [ -d "Tester/Agent-127.0.0.1-3000/logs" ]; then
    LATEST_LOG=$(find Tester/Agent-127.0.0.1-3000/logs -name "*.log" -type f -exec ls -t {} + | head -1)
    if [ -n "$LATEST_LOG" ]; then
        echo "📊 Debug output from: $LATEST_LOG"
        grep -E "(DEBUG|OnTick|OnInit|Swarm|Agent|Error)" "$LATEST_LOG" | head -20
    fi
else
    echo "❌ No agent logs found"
fi

echo "✅ Debug test completed"
