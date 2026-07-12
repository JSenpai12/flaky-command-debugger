#!/bin/bash

n=$(( RANDOM % 100 ))
if [[ n -eq 42 ]]; then
   echo "Something went wrong"
   exit 1
fi

echo "Everything went according to plan"
