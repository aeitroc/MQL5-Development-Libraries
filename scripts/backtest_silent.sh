#!/bin/bash

# Headless MT5 Backtest Script
clear

WINE_PREFIX="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5"
EA_NAME="TestGoogleAI"
SYMBOL="EURUSD"
TIMEFRAME="PERIOD_M5"
FROM_DATE="2025.01.06"
TO_DATE="2025.01.10"

echo "🤖 Silent Backtest Mode: $EA_NAME"
echo "📊 $SYMBOL, $TIMEFRAME, Balance: 1000 USD"

export WINEPREFIX="$WINE_PREFIX"
export WINEDEBUG=-all

cd "/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5/drive_c/Program Files/MetaTrader 5"

# Clean previous results (safer - only specific files)
find . -name "*.log" -path "./Tester/*" -not -path "./Tester/Agent-*/profiles/*" -delete 2>/dev/null || true
find . -name "*.htm" -path "./Tester/*" -not -path "./Tester/Agent-*/profiles/*" -delete 2>/dev/null || true

echo "🔇 Starting silent backtest..."

# Run MetaTester in silent mode with minimal output
wine metatester64.exe \
    /expert:"$EA_NAME" \
    /symbol:"$SYMBOL" \
    /period:"$TIMEFRAME" \
    /from:"$FROM_DATE" \
    /to:"$TO_DATE" \
    /model:1 \
    /deposit:1000 \
    /currency:USD \
    /optimization:0 \
    /shutdown \
    > /dev/null 2>&1

echo "✅ Silent backtest completed"

# Check results
TESTER_DIR="Tester"
if [ -d "$TESTER_DIR" ]; then
    echo "📊 Results found:"
    ls -la "$TESTER_DIR"/*.log "$TESTER_DIR"/*.htm 2>/dev/null | tail -5
    
    # Look for today's log
    TODAY_LOG="$TESTER_DIR/$(date +'%Y%m%d').log"
    if [ -f "$TODAY_LOG" ]; then
        echo ""
        echo "📄 Today's Log: $TODAY_LOG"
        echo "💰 Final balance search..."
        grep -i "balance\|final\|result\|profit" "$TODAY_LOG" | tail -3
    fi
fi

echo "🏁 Silent backtest execution completed!"
