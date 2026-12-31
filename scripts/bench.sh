#!/bin/bash
set -u
bin=$(cd "$(dirname "$0")/.." && pwd)/samebox
work=$(mktemp -d); host= peer=
trap 'kill -9 $host $peer 2>/dev/null; rm -rf "$work"' EXIT
now() { perl -MTime::HiRes=time -e 'printf "%.0f\n", time*1000'; }
mkdir -p "$work/a" "$work/b"
"$bin" start "$work/a" 47391 >"$work/log" 2>&1 & host=$!
sleep 0.5
"$bin" join "$work/b" 127.0.0.1:47391 <<<"$(sed -n 's/.*pairing code: //p' "$work/log")" >"$work/log2" 2>&1 & peer=$!
sleep 1
for i in $(seq 1 20); do
  t=$(now); echo "edit $i" >"$work/a/n.txt"
  until grep -q "edit $i\$" "$work/b/n.txt" 2>/dev/null; do sleep 0.005; done
  echo $(( $(now) - t ))
done | sort -n | awk '{v[NR]=$1} END {print "edit to visible: median " v[10] " ms, slowest " v[20] " ms (20 runs)"}'
dd if=/dev/urandom of="$work/big" bs=1048576 count=1024 2>/dev/null
t=$(now); mv "$work/big" "$work/a/big.bin"
until [ -e "$work/b/big.bin" ]; do sleep 0.05; done
echo "1 GB file: $(( $(now) - t )) ms on one machine"
cpu() { ps -o time= -p "$1" | awk -F: '{print ($1*60+$2)*1000}'; }
idle() { local c=$(cpu $host); sleep 8; echo "idle with $1: $(( ($(cpu $host) - c) / 80 ))% of one core, $(( $(ps -o rss= -p $host) / 1024 )) MB memory"; }
idle "2 files"
mkdir "$work/a/many"; for i in $(seq 1 2000); do echo "$i" >"$work/a/many/$i.txt"; done
t=$(now); until [ "$(ls "$work/b/many" 2>/dev/null | wc -l)" -eq 2000 ]; do sleep 0.1; [ $(( $(now) - t )) -gt 40000 ] && break; done
echo "2000 small files: $(ls "$work/b/many" | wc -l | tr -d ' ') arrived in $(( $(now) - t )) ms"
idle "2000 files"
echo "disconnects: $(grep -c disconnected "$work/log2")"
ls -l "$bin" | awk '{print "app size: " int($5/1000) " KB"}'
