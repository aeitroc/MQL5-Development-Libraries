#!/bin/bash

# MQL5 Compiler with File Names and Line Numbers
clear

WINE_PREFIX="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5"
FILENAME="$1"

if [ -z "$1" ]; then
    echo "Usage: $0 <filename.mq5>"
    exit 1
fi

echo "⌛ Compiling: $(basename "$FILENAME")"

export WINEPREFIX="$WINE_PREFIX"
export WINEDEBUG=-all

WIN_SOURCE="C:\\MT5\\MQL5\\$(echo "$FILENAME" | sed 's|/|\\|g')"
WIN_LOG="C:\\MT5\\MQL5\\compilation.log"

wine "C:\\MT5\\metaeditor64.exe" /compile:"$WIN_SOURCE" /log:"$WIN_LOG" > /dev/null 2>&1

LOG_UNIX_PATH="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5/drive_c/MT5/MQL5/compilation.log"

if [ -f "$LOG_UNIX_PATH" ] && [ -s "$LOG_UNIX_PATH" ]; then
    LOG_CONTENT=$(iconv -f UTF-16LE -t UTF-8 "$LOG_UNIX_PATH" 2>/dev/null || cat "$LOG_UNIX_PATH")
    
    echo ""
    echo "🚨 Issues to Fix:"
    echo "================"
    
    # Process each error/warning line
    echo "$LOG_CONTENT" | grep -E "(error [0-9]+:|warning [0-9]+:)" | while IFS= read -r line; do
        # Extract filename (get everything after last \ and before the colon)
        FULL_PATH=$(echo "$line" | sed -E 's/^(.*\.mqh?)\([0-9,]+\).*/\1/')
        FILENAME_ONLY=$(basename "$FULL_PATH" | sed 's/\.mqh\?$//')
        
        # Extract line number
        LINE_NUM=$(echo "$line" | grep -o '([0-9]\+,[0-9]\+)' | sed 's/[(),]//g' | cut -d' ' -f1)
        
        # Extract error/warning message
        MESSAGE=$(echo "$line" | sed -E 's/.*: (error|warning) [0-9]+: (.+)/\2/')
        
        # Format output with filename on the left
        if [[ "$line" =~ error ]]; then
            printf "%-25s Line %-8s ❌ %s\n" "$FILENAME_ONLY.mqh" "$LINE_NUM" "$MESSAGE"
        elif [[ "$line" =~ warning ]]; then
            printf "%-25s Line %-8s ⚠️  %s\n" "$FILENAME_ONLY.mqh" "$LINE_NUM" "$MESSAGE"
        fi
    done
    
    # Show summary
    RESULT=$(echo "$LOG_CONTENT" | grep "Result:" | sed 's/Result: //')
    echo ""
    echo "📊 $RESULT"
    
    EX5_PATH="/Users/besi/Library/Application Support/net.metaquotes.wine.metatrader5/drive_c/MT5/MQL5/$(dirname "$FILENAME")/$(basename "$FILENAME" .mq5).ex5"
    [ -f "$EX5_PATH" ] && echo "🎉 Compilation successful!"
    
else
    echo "❌ No compilation output generated"
fi
