#!/bin/bash

if [ $# -ne 2 ]; then
    echo "Kasutamine: $0 kasutajad_fail paroolid_fail"
    exit 1
fi

kasutajad=$1
paroolid=$2

paste -d: "$kasutajad" "$paroolid" | while IFS=: read kasutaja parool; do
    useradd -m "$kasutaja"
    echo "$kasutaja:$parool" | chpasswd
done

echo "Kõik kasutajad ja paroolid on lisatud."
