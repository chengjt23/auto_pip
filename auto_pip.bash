#!/bin/bash

COMMAND="python audio_editor_debug.py"

MAX_ITERATIONS=50
iteration=0

while [ $iteration -lt $MAX_ITERATIONS ]; do
    echo "================================"
    echo "Iteration: $((iteration + 1))"
    echo "Running command: $COMMAND"
    echo "================================"
    
    output=$(eval $COMMAND 2>&1)
    exit_code=$?
    
    echo "$output"
    
    if echo "$output" | grep -q "ModuleNotFoundError: No module named"; then
        module_name=$(echo "$output" | grep "ModuleNotFoundError: No module named" | sed -n "s/.*No module named '\([^']*\)'.*/\1/p" | head -1)
        
        if [ -z "$module_name" ]; then
            module_name=$(echo "$output" | grep "ModuleNotFoundError: No module named" | sed -n 's/.*No module named \([^ ]*\).*/\1/p' | head -1)
        fi
        
        if [ -n "$module_name" ]; then
            echo ""
            echo "================================"
            echo "Detected missing module: $module_name"
            echo "Installing with pip..."
            echo "================================"
            pip install "$module_name" -i https://pypi.tuna.tsinghua.edu.cn/simple
            
            if [ $? -eq 0 ]; then
                echo "Successfully installed $module_name"
                iteration=$((iteration + 1))
            else
                echo "Failed to install $module_name"
                exit 1
            fi
        else
            echo "Failed to extract module name"
            exit 1
        fi
    elif [ $exit_code -eq 0 ]; then
        echo ""
        echo "================================"
        echo "Command executed successfully!"
        echo "================================"
        exit 0
    else
        echo ""
        echo "================================"
        echo "Command failed with exit code $exit_code"
        echo "No ModuleNotFoundError detected. Exiting."
        echo "================================"
        exit $exit_code
    fi
done

echo ""
echo "================================"
echo "Reached maximum iterations ($MAX_ITERATIONS). Exiting."
echo "================================"
exit 1

