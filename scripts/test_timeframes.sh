#!/bin/bash

echo "🧪 Swarm Intelligence Timeframe Testing"
echo "======================================="

# Test M5 (Current)
echo "📊 Testing M5 (5-minute) - Quick validation..."
./test_simple.sh

# Check for recent trades
echo "📋 Checking M5 results..."
find . -name "*.log" -newer /tmp/test_start -exec grep -l "Agent.*opened\|CTrade::OrderSend" {} \; 2>/dev/null | head -3

echo ""
echo "🕐 H1 (1-hour) is your OPTIMAL timeframe because:"
echo "   ✅ Pheromone system configured for PERIOD_H1"
echo "   ✅ ATR calculations use 14-period on H1"
echo "   ✅ Perfect for swarm decision cycles"
echo "   ✅ Reduces noise, maintains responsiveness"

echo ""
echo "🕓 H4 (4-hour) recommended for:"
echo "   ✅ Production trading"
echo "   ✅ Stronger trend detection" 
echo "   ✅ Better evolutionary adaptation"
echo "   ✅ More stable results"

echo ""
echo "⚠️  To change timeframe, modify in SwarmIntelligenceTrading.mq5:"
echo "   Line ~489: PERIOD_H1 → PERIOD_H4 (for H4)"
echo "   Recompile and test"

echo ""
echo "🎯 RECOMMENDATION: Start with H1, then test H4 for production"
