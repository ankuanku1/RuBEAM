#!/bin/zsh
# Action Cable on RuBEAM, Puma and Falcon: zsh bench/cable/run.sh [rubeam puma falcon]
# (CONNS="1000"; one process each: Rails' async adapter reaches no further)
# N=8 runs Puma and Falcon as in production: that many processes, and a Redis of its own
# between them (port 9379). RuBEAM stays one process without one; REDIS=1 gives it Redis too.
cd "${0:A:h}/../.."
V=${RAILS:-~/rubeam-vendor/rails-master} PORT=9391 N=${N:-1} RPORT=9379
I=(); for l in activesupport activemodel activerecord actionview actionpack actioncable; do I+=(-I $V/$l/lib); done
[ $# -eq 0 ] && set -- rubeam puma falcon
ulimit -n 20000
P=; stop() { [ -n "$P" ] && kill $P 2>/dev/null && wait $P 2>/dev/null; P= }
R=
if [ $N -gt 1 ] || [ -n "$REDIS" ]; then
  if nc -z 127.0.0.1 $RPORT 2>/dev/null; then echo "something is listening on port $RPORT already"; exit 1; fi
  redis-server --port $RPORT --bind 127.0.0.1 --save "" --appendonly no > /dev/null 2>&1 &
  R=$!
fi
trap 'stop; [ -n "$R" ] && kill $R 2>/dev/null && wait $R 2>/dev/null' EXIT; trap 'exit 1' INT TERM HUP PIPE
for s in $@; do for n in ${=CONNS:-1000}; do
  if nc -z 127.0.0.1 $PORT 2>/dev/null; then echo "something is listening on port $PORT already"; exit 1; fi
  LOG=$(mktemp) W=(-w $N -t 3:3)
  [ $N -eq 1 ] && W=(-t 5:5)
  unset CABLE_REDIS
  if [ -n "$R" ] && [ $s != rubeam -o -n "$REDIS" ]; then export CABLE_REDIS=redis://127.0.0.1:$RPORT/0; fi
  case $s in
    rubeam) ${BIN:-./rubeam} $I serve bench/cable/config.ru -p $PORT -o 127.0.0.1 ;;
    puma) RACK_ENV=production ruby --yjit -W0 $I -S puma --no-config -e production $W -b tcp://127.0.0.1:$PORT bench/cable/config.ru ;;
    falcon) RACK_ENV=production ruby --yjit -W0 $I -S falcon serve -b http://127.0.0.1:$PORT -n $N -c bench/cable/config.ru ;;
  esac > $LOG 2>&1 </dev/null &
  P=$!
  for i in {1..600}; do nc -z 127.0.0.1 $PORT 2>/dev/null && break; kill -0 $P 2>/dev/null || break; sleep 0.3; done
  [ $N -gt 1 ] && sleep 5 # (every process is up)
  echo "$s${CABLE_REDIS:+ with Redis}, load average $(uptime | sed 's/.*averages*: //')"
  elixir bench/cable/load.exs $PORT $n $P 2>&1 | head -30
  stop
done; done
