#!/bin/bash

# File to store the total memory usage and count
file="memory_usage.txt"

# Get current memory usage using 'free' (used memory in megabytes)
current_usage=$(free -m | awk '/^Mem:/{print $3}')

# Check if the file exists and has content; if not, initialize it
if [ ! -s "$file" ]; then
    echo "0 0" > "$file"
fi

# Read the total usage and count from the file
read -r total_usage count < "$file"

# Update the total usage and count
new_total_usage=$(($total_usage + $current_usage))
new_count=$(($count + 1))

# Calculate the new average
new_avg=$(echo "scale=2; $new_total_usage / $new_count" | bc)

# Save the new total and count back to the file
echo "$new_total_usage $new_count" > "$file"

# Output the new average
echo "$new_avg"
echo "# HELP custom_mem_avg this is a custom script to calculate the memory avg"
echo "# TYPE custom_mem_avg gauge"
echo "custom_mem_avg{creator=\"nasr\"} $new_avg"