#!/bin/bash

count=0
while true; do
    let count+=1
    ./flaky.sh > stdout.log 2> stderr.log
    status=$?

    if [[ "$status" -ne 0 ]]; then
        break
    fi
done

echo "Failed after $count runs"
echo "----- STDOUT -----"
cat stdout.log
echo "----- STDERR -----"
cat stderr.log
