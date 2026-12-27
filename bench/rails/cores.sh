#!/bin/zsh
# How each server's requests/s grow with the cores it may use:
#   zsh bench/rails/cores.sh [rubeam puma falcon]     (CORES="1 2 4 6" SECS=3 ROUNDS=2)
# n cores are n processes for Puma and Falcon, n schedulers for RuBEAM (and n for its
# SQLite calls: at most 2n threads, seldom busy at once). The system places the threads:
# macOS can't pin them. The load, 8 connections a core, comes from the same machine, so
# leave it a core or two: on 6 fast cores, what 6 lose is partly wrk's.
# What a server uses is given as CPU per request, its processes' time over its requests.
cd "${0:A:h}/../.."
V=${RAILS:-~/rubeam-vendor/rails-master}
I=(-I $V/activesupport/lib -I $V/activemodel/lib -I $V/activerecord/lib -I $V/actionview/lib -I $V/actionpack/lib)
export APP_DB=$(mktemp -d)/app.db
PORT=9378 U=http://127.0.0.1:9378 S=${SECS:-3}
[ $# -eq 0 ] && set -- rubeam puma falcon
ruby $I -e 'require "./bench/rails/app"' || exit 1
P=
stop() { [ -n "$P" ] && kill $P 2>/dev/null && wait $P 2>/dev/null; P= }
trap stop EXIT; trap 'exit 1' INT TERM HUP PIPE
# CPU seconds of the server and its processes
cpu() { ps -Ao pid=,ppid=,time= | awk -v r=$P '{split($3,a,":"); t=0; for(i=1;i in a;i++) t=t*60+a[i]; p[$1]=$2; c[$1]=t} END {for(i in p){j=i; while(j!=r && (j in p) && j>1) j=p[j]; if(j==r) s+=c[i]} print s}' }
echo "server cores path        req/s   p99       CPU ms/request   cores used"
for round in {1..${ROUNDS:-2}}; do for n in ${=CORES:-1 2 4 6}; do for s in $@; do
  if nc -z 127.0.0.1 $PORT 2>/dev/null; then echo "something is listening on port $PORT already"; exit 1; fi
  LOG=$(mktemp)
  case $s in
    rubeam) SEED=0 ERL_FLAGS="+S $n:$n +SDcpu $n:$n +SDio $n $ERL_FLAGS" ${BIN:-./rubeam} $I serve bench/rails/servers.ru -p $PORT -o 127.0.0.1 ;;
    puma) W=(-w $n); [ $n -eq 1 ] && W=(); SEED=0 RACK_ENV=production ruby --yjit $I -S puma --no-config -e production $W -t 3:3 -b tcp://127.0.0.1:$PORT bench/rails/servers.ru ;;
    falcon) SEED=0 RACK_ENV=production ruby --yjit $I -r ./bench/rails/fibers -S falcon serve -b $U -n $n -c bench/rails/servers.ru ;;
  esac > $LOG 2>&1 </dev/null &
  P=$!
  for i in {1..600}; do nc -z 127.0.0.1 $PORT 2>/dev/null && break; kill -0 $P 2>/dev/null || break; sleep 0.3; done
  sleep 2
  c=$(( n * 8 )); t=$(( n < 2 ? 1 : 2 ))
  for u in /posts /posts/3 /compute; do wrk -t$t -c$c -d2s $U$u > /dev/null; done
  for u in /posts /posts/3 /compute; do
    a=$(cpu); wrk -t$t -c$c -d${S}s --latency $U$u > $LOG.w; b=$(cpu)
    awk -v s=$s -v n=$n -v u=$u -v c=$(( b - a )) -v d=$S '/99%/ {p=$2} /requests in/ {r=$1} /Requests\/sec/ {q=$2} /Non-2xx|Socket errors/ {e=$0}
      END {printf "%-6s %d     %-9s %7.0f   %-9s %6.3f           %4.1f   %s\n", s, n, u, q, p, (r ? c*1000/r : 0), c/d, e}' $LOG.w
  done
  stop
  for i in {1..50}; do nc -z 127.0.0.1 $PORT 2>/dev/null || break; sleep 0.2; done
done; done; done
