#!/bin/bash
cd "$(dirname "$0")"
if [ ! -f morning-bouquet ] || [ MorningBouquet.swift -nt morning-bouquet ]; then
  echo "Building..."
  swiftc MorningBouquet.swift -o morning-bouquet || exit 1
fi
./morning-bouquet
