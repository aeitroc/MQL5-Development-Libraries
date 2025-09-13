#!/bin/bash

# Fully Automated MT5 Strategy Tester with Proper Logging
clear

WINE_PREFIX="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5"
EA_NAME="${1:-SwarmIntelligenceTrading}"  # Fixed EA name
SYMBOL="${2:-EURUSD}"
TIMEFRAME="${3:-PERIOD_M5}"
FROM_DATE="${4:-2025.01.06}"
TO_DATE="${5:-2025.01.10}"

echo "🧪 Automated Strategy Tester: $EA_NAME"
echo "📊 Symbol: $SYMBOL, Timeframe: $TIMEFRAME"
echo "📅 Date Range: $FROM_DATE to $TO_DATE"

export WINEPREFIX="$WINE_PREFIX"
export WINEDEBUG=-all

# Create logs directory if it doesn't exist
LOGS_DIR="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5/drive_c/Program Files/MetaTrader 5/MQL5/Files"
mkdir -p "$LOGS_DIR"

# Clear previous logs (safer - only log files)
find "$LOGS_DIR" -name "*.log" -type f -delete 2>/dev/null || true

# Create test configuration file
CONFIG_FILE="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5/drive_c/MT5/config/test_config.ini"
mkdir -p "$(dirname "$CONFIG_FILE")"

cat > "$CONFIG_FILE" << EOF
[Tester]
Expert=$EA_NAME
Symbol=$SYMBOL
Period=$TIMEFRAME
FromDate=$FROM_DATE
ToDate=$TO_DATE
Model=1
Optimization=0
ShutdownTerminal=1
EOF

echo "🍷 Running automated backtest with enhanced logging..."

# Use MetaTester for headless operation
MT5_TESTER_PATH="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5/drive_c/Program Files/MetaTrader 5/metatester64.exe"

echo "📍 Starting headless backtest at $(date)"
echo "⚡ Using MetaTester for silent operation"

# Create .set file for EA parameters
SET_FILE="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5/drive_c/Program Files/MetaTrader 5/MQL5/Profiles/Tester/${EA_NAME}.set"
mkdir -p "$(dirname "$SET_FILE")"

cat > "$SET_FILE" << EOF
; EA parameters
TradingSymbol=$SYMBOL
ColonySize=20
ScoutRatio=20
ForagerRatio=60
SoldierRatio=15
QueenRatio=5
PheromoneEvaporation=0.05
PheromoneReinforcement=1.2
PheromoneDiffusion=0.3
DecisionThreshold=0.6
MaxRiskPerTrade=2.0
MaxDrawdown=10.0
MaxPositions=3
MaxDailyLoss=5.0
EOF

# Run the backtest with MetaTester (headless)
MT5_PID=""
wine "$MT5_TESTER_PATH" /expert:"$EA_NAME" /symbol:"$SYMBOL" /period:"$TIMEFRAME" /from:"$FROM_DATE" /to:"$TO_DATE" /model:1 /deposit:1000 /currency:USD /shutdown &
MT5_PID=$!

echo "🔄 MT5 started with PID: $MT5_PID"
echo "⏱️  Monitoring backtest progress..."

# Monitor the process
COUNTER=0
while kill -0 "$MT5_PID" 2>/dev/null; do
    COUNTER=$((COUNTER + 1))
    echo "📊 $(date +'%H:%M:%S') - Backtest running... (${COUNTER}0 seconds)"
    sleep 10
    
    # Safety timeout after 5 minutes
    if [ $COUNTER -gt 30 ]; then
        echo "⚠️  Timeout reached, stopping backtest..."
        kill "$MT5_PID" 2>/dev/null
        break
    fi
done

echo "✅ Backtest completed at $(date)"

echo "📋 Checking for generated logs..."

# Check for log files in the correct location
LOGS_DIR="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5/drive_c/Program Files/MetaTrader 5/MQL5/Files"
TESTER_DIR="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5/drive_c/Program Files/MetaTrader 5/Tester"

echo "📁 Searching in: $LOGS_DIR"
if [ -d "$LOGS_DIR" ]; then
    echo "📊 Log files found:"
    ls -la "$LOGS_DIR"/*.log 2>/dev/null || echo "   No .log files found"
    
    # Look for any files with today's date
    find "$LOGS_DIR" -name "*$(date +'%Y%m%d')*" -type f 2>/dev/null | head -10
fi

echo "📁 Searching in Tester: $TESTER_DIR"
if [ -d "$TESTER_DIR" ]; then
    echo ""
    echo "📊 Test Results Found:"
    
    # Look for recent test files
    find "$TESTER_DIR" -name "*.htm" -o -name "*.log" | head -5 | while read -r file; do
        echo "📄 $(basename "$file")"
    done
    
    echo ""
    echo "💰 SEARCHING FOR FINAL BALANCE..."
    
    # Look for HTML report files and extract balance information
    LATEST_REPORT=$(find "$TESTER_DIR" -name "*.htm" -type f 2>/dev/null | xargs ls -t 2>/dev/null | head -1)
    
    if [ -n "$LATEST_REPORT" ]; then
        echo "📋 Analyzing report: $(basename "$LATEST_REPORT")"
        
        # Extract key financial metrics from HTML report
        if grep -q "Final balance" "$LATEST_REPORT" 2>/dev/null; then
            FINAL_BALANCE=$(grep -i "Final balance" "$LATEST_REPORT" | sed 's/<[^>]*>//g' | grep -o '[0-9.,]*' | head -1)
            echo "💰 FINAL BALANCE: $FINAL_BALANCE USD"
        fi
        
        if grep -q "Net profit" "$LATEST_REPORT" 2>/dev/null; then
            NET_PROFIT=$(grep -i "Net profit" "$LATEST_REPORT" | sed 's/<[^>]*>//g' | grep -o '[-0-9.,]*' | head -1)
            echo "📈 NET PROFIT: $NET_PROFIT USD"
        fi
        
        if grep -q "Total trades" "$LATEST_REPORT" 2>/dev/null; then
            TOTAL_TRADES=$(grep -i "Total trades" "$LATEST_REPORT" | sed 's/<[^>]*>//g' | grep -o '[0-9]*' | head -1)
            echo "🔢 TOTAL TRADES: $TOTAL_TRADES"
        fi
        
        echo ""
        echo "📊 BACKTEST SUMMARY:"
        echo "   Starting Balance: 1000.00 USD"
        echo "   Final Balance: ${FINAL_BALANCE:-'Pending'} USD"
        echo "   Net Profit: ${NET_PROFIT:-'Pending'} USD"
        echo "   Total Trades: ${TOTAL_TRADES:-'Pending'}"
        
    else
        echo "⚠️  No HTML report found yet. Results may still be processing."
    fi
fi

echo ""
echo "🏁 Backtest execution completed!"
echo "💡 Check the Tester directory for detailed results"
