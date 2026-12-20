#!/usr/bin/env bash
# Run the built service against synthetic sensors. Never expose the host's sysfs.
set -euo pipefail
unit=${1:?Pass the built Leng system path}/etc/systemd/system/fancontrol.service
pre=$(sed -n 's/^ExecStartPre=\([^ ]*\).*/\1/p' "$unit")
read -r daemon config < <(sed -n 's/^ExecStart=//p' "$unit")
path=$(sed -n 's/^Environment="PATH=\(.*\)"$/\1/p' "$unit")

bwrap --unshare-pid --ro-bind /nix/store /nix/store --dev /dev --proc /proc \
  --tmpfs /sys --tmpfs /run --dir /run/fancontrol --setenv PATH "$path" \
  -- "$(readlink -f "$BASH")" -seu -- "$pre" "$daemon" "$config" <<'TEST'
pre=$1
daemon=$2
config=$3
base=/sys/devices/platform/it87.2608/hwmon
chip=$base/hwmon4
mkdir -p "$chip"
echo zenpower > "$chip/name"
if "$pre"; then exit 1; fi
echo it8603 > "$chip/name"
if "$pre"; then exit 1; fi
echo 1280 > "$chip/fan2_input"
# No fan3_input is provided. Both outputs must still work.
for n in 2 3; do
  echo 60 > "$chip/pwm$n"
  echo 2 > "$chip/pwm${n}_enable"
done

for sample in 35000:0 60000:109 81000:255; do
  echo "${sample%:*}" > "$chip/temp1_input"
  "$pre"
  [[ /run/fancontrol/chip -ef "$chip" ]]
  "$daemon" "$config" > /run/log 2>&1 &
  pid=$!
  for i in {1..100}; do
    if grep -q 'Starting automatic fan control' /run/log &&
       [[ $(<"$chip/pwm2") == "${sample#*:}" && $(<"$chip/pwm3") == "${sample#*:}" ]]; then
      break
    fi
    sleep 0.05
  done
  for n in 2 3; do
    [[ $(<"$chip/pwm${n}_enable") == 1 && $(<"$chip/pwm$n") == "${sample#*:}" ]] || { cat /run/log; exit 1; }
  done
  kill -TERM "$pid"
  wait "$pid"
  for n in 2 3; do
    [[ $(<"$chip/pwm${n}_enable") == 2 && $(<"$chip/pwm$n") == 60 ]]
  done
  echo "Passed $sample on both channels and restored automatic mode"
  if [[ $chip == "$base/hwmon4" ]]; then
    mv "$chip" "$base/hwmon12"
    chip=$base/hwmon12
  fi
done
TEST
