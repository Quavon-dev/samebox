#!/bin/bash
set -u
bin=$(cd "$(dirname "$0")/.." && pwd)/samebox
port=${1:-47390}
work=$(mktemp -d)
a=$work/a b=$work/b
host= peer= failed=0
stop() { for p in $host $peer; do kill -9 "$p" 2>/dev/null; wait "$p" 2>/dev/null; done; }
trap 'stop; rm -rf "$work"' EXIT
start_host() { "$bin" start "$a" "$port" >>"$work/a.log" 2>&1 & host=$!; }
start_peer() { "$bin" join "$b" "127.0.0.1:$port" <<<"$code" >>"$work/b.log" 2>&1 & peer=$!; }
until_true() { local i; for i in $(seq 1 200); do eval "$1" 2>/dev/null && return 0; sleep 0.05; done; return 1; }
check() { if until_true "$2"; then echo "ok   $1"; else echo "FAIL $1"; failed=1; fi; }
now() { perl -MTime::HiRes=time -e 'printf "%.0f\n", time*1000'; }

mkdir -p "$a/docs" "$b"
echo "hello from a" >"$a/docs/one.txt"
echo "hello from b" >"$b/two.txt"
start_host
until_true 'grep -q "pairing code: " "$work/a.log"'
code=$(sed -n 's/.*pairing code: //p' "$work/a.log")

"$bin" join "$b" "127.0.0.1:$port" <<<"00000-00000-00000-00000" >"$work/x.log" 2>&1 & peer=$!
check "a wrong code is refused on both sides" 'grep -q "pairing code was not accepted" "$work/x.log" && grep -q "refused a computer" "$work/a.log"'
[ -e "$b/docs" ] || [ -e "$b/.samebox/link" ] && { echo "FAIL a wrong code changed the folder"; failed=1; }
kill -9 $peer; wait $peer 2>/dev/null

perl -MSocket -e 'for (1..20) { socket(my $s, PF_INET, SOCK_STREAM, 0); connect($s, sockaddr_in($ARGV[0], INADDR_LOOPBACK)); setsockopt($s, SOL_SOCKET, SO_LINGER, pack("ii", 1, 0)); close $s }' "$port"
start_peer
check "files travel both ways" 'cmp -s "$a/docs/one.txt" "$b/docs/one.txt" && cmp -s "$a/two.txt" "$b/two.txt"'
code=

t=$(now); echo "edited on b" >"$b/docs/one.txt"
check "an edit arrives" 'grep -q "edited on b" "$a/docs/one.txt"'
echo "     after $(( $(now) - t )) ms"
check "the old version is kept" 'grep -rq "hello from a" "$a/.samebox/history"'

rm "$a/two.txt"
check "a delete follows" '[ ! -e "$b/two.txt" ]'
check "the deleted file is recoverable" 'grep -rq "hello from b" "$b/.samebox/history"'

mkdir "$b/closed"; echo same >"$b/closed/z.txt"; until_true '[ -e "$a/closed/z.txt" ]'
chmod 444 "$b/closed"; echo same >"$a/open.txt"; echo more >"$b/more.txt"
check "a closed folder does not stop the rest" 'grep -q same "$b/open.txt" && grep -q more "$a/more.txt" && [ -e "$a/closed/z.txt" ]'
chmod 755 "$b/closed"
check "the connection survived" '[ $(grep -c "^connected" "$work/b.log") = 1 ] && ! grep -q disconnected "$work/a.log"'

kill -9 $peer; wait $peer 2>/dev/null
echo "offline edit a" >"$a/docs/one.txt"; echo "offline edit b" >"$b/docs/one.txt"
start_peer
check "conflicting offline edits are both kept" '[ $(ls "$a/docs" | wc -l) = 2 ] && [ $(ls "$b/docs" | wc -l) = 2 ] && diff -r -x .samebox "$a" "$b" >/dev/null && cat "$a"/docs/* | grep -q "edit a" && cat "$a"/docs/* | grep -q "edit b"'

dd if=/dev/urandom of="$work/big" bs=1048576 count=300 2>/dev/null
mv "$work/big" "$a/big.bin"
until_true '[ $(ls "$b/.samebox/chunks" | wc -l) -gt 20 ]'
kill -9 $peer; wait $peer 2>/dev/null
have=$(ls "$b/.samebox/chunks" | wc -l | tr -d ' ')
[ "$have" -gt 20 ] || { echo "FAIL no received pieces were kept"; failed=1; }
[ -e "$b/big.bin" ] && { echo "FAIL a partial file was visible"; failed=1; }
start_peer; sleep 0.3
kill -9 $host; wait $host 2>/dev/null; start_host
check "a 300 MB file survives killing both sides mid-transfer ($have of 1200 pieces were kept)" 'cmp -s "$a/big.bin" "$b/big.bin"'

printf 'X' | dd of="$b/big.bin" bs=1 seek=150000000 conv=notrunc 2>/dev/null
check "a one-byte change in 300 MB arrives" 'cmp -s "$a/big.bin" "$b/big.bin"'
rm -r "$b/docs"; echo "now a file" >"$b/docs"
check "a folder can become a file" 'grep -q "now a file" "$a/docs"'
check "both folders are identical" 'diff -r -x .samebox "$a" "$b"'
[ $failed = 0 ] && echo "all passed" || { echo "--- a"; tail -20 "$work/a.log"; echo "--- b"; tail -20 "$work/b.log"; }
exit $failed
