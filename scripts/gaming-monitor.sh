#!/bin/bash
# Run with Bash on Unraid. See lab-journal/2026-12-16.md for the sampling method.
# Adjust the AMD PCI path, Ethernet interface, NVIDIA index and container names
# to match the host before use. No clock or voltage controls are written.
export LC_ALL=C
umask 077
script=$(readlink -f "$0") || exit 1
for cmd in bash flock awk timeout nohup; do
  command -v "$cmd" >/dev/null || { echo "Missing command $cmd"; exit 1; }
done
mkdir -p "$HOME/gaming-monitor" || exit 1
cd "$HOME/gaming-monitor" || exit 1
running() { ! flock -n monitor.lock true; }
report() {
  if running; then echo "Running"; else echo "Stopped"; fi
  if [[ -s latest.csv ]]; then
    echo "Samples: $(( $(wc -l < latest.csv) - 1 ))"
    head -n 1 latest.csv
    tail -n 1 latest.csv
  fi
}
case "$1" in
  start)
    if running; then echo "Already running"; exit; fi
    nohup bash "$script" collect </dev/null >monitor.log 2>&1 &
    for i in {1..12}; do
      sleep 1
      if running && [[ -s latest.csv ]] && (( $(wc -l <latest.csv) > 1 )); then
        echo "Recording every 5 seconds. Stops automatically after 8 hours."
        echo "Use the stop command when done."
        report
        exit
      fi
    done
    report
    tail -n 5 monitor.log
    exit ;;
  status) report; exit ;;
  idle|game|plex|both|cooldown)
    if ! running; then echo "Start the monitor first."; exit 1; fi
    echo "$1" > phase.new && mv phase.new phase
    echo "Next samples marked $1"
    exit ;;
  stop)
    if running; then
      touch stop
      flock -w 20 monitor.lock true || { echo "Still stopping. Check status again."; exit 1; }
    fi
    report
    echo "Copy the CSV before rebooting. The latest run is at $PWD/latest.csv"
    exit ;;
  export)
    if running; then echo "Stop monitoring before exporting."; exit 1; fi
    [[ -s latest.csv && -d /mnt/user/diagnostics ]] || { echo "Missing CSV or diagnostics share."; exit 1; }
    out=$(mktemp /mnt/user/diagnostics/gaming-XXXXXX.csv) || exit 1
    cat latest.csv >"$out" && chmod 0640 "$out" && chown nobody:users "$out" && echo "Saved $out"
    exit $? ;;
  collect) ;;
  *) echo "Choose start, status, idle, game, plex, both, cooldown, stop or export"; exit 1 ;;
esac

exec 9>monitor.lock || exit 1
flock -n 9 || exit 1
rm -f stop
echo idle >phase
file="gaming-$(date +%Y%m%d-%H%M%S)-$$.csv"
echo 'local_time,elapsed_s,phase,cpu_busy_pct,busiest_thread_pct,iowait_pct,cpu_C,ram_available_GiB,rx_busy_pct,rx_vram_MiB,rx_edge_C,rx_junction_C,rx_mem_C,rx_fan_rpm,rx_W,quadro_gpu_pct,quadro_enc_pct,quadro_dec_pct,quadro_vram_MiB,quadro_C,quadro_W,eth0_in_Mbps,eth0_out_Mbps,steam_cpu_pct,steam_ram_MiB,plex_cpu_pct,plex_ram_MiB' >"$file" || exit 1
ln -sfn "$file" latest.csv || exit 1
rx=/sys/bus/pci/devices/0000:03:00.0
rhw=("$rx"/hwmon/hwmon*)
cpu=/nonexistent
for p in /sys/class/hwmon/hwmon*; do
  [[ $(cat "$p/name" 2>/dev/null) == k10temp ]] && cpu=$p
done
net=/sys/class/net/eth0/statistics
number() {
  local val
  if [[ -r $1 ]] && read -r val < "$1" && [[ $val =~ ^-?[0-9]+$ ]]; then
    echo "$val"
  else echo NA; fi
}
counter_snapshot() {
  read -r tick _ </proc/uptime
  inbytes=$(number "$net/rx_bytes")
  outbytes=$(number "$net/tx_bytes")
  stat=$(grep '^cpu' /proc/stat)
}
counter_snapshot
begin=$tick
start=$SECONDS
sleep 1
while [[ ! -e stop ]] && (( SECONDS-start < 28800 )); do
  oldtick=$tick; oldin=$inbytes; oldout=$outbytes; oldstat=$stat
  counter_snapshot
  timestamp=$(date +%FT%T%z)
  label=$(<phase)
  cpuvals=$(awk '
    NR==FNR {t[$1]=$2+$3+$4+$5+$6+$7+$8+$9; idle[$1]=$5; wait[$1]=$6; next}
    $1 in t {
      d=$2+$3+$4+$5+$6+$7+$8+$9-t[$1]
      if(d<=0) next
      w=$6-wait[$1]; if(w<0)w=0
      u=100*(d-($5-idle[$1])-w)/d
      if($1=="cpu"){busy=u; io=100*w/d}
      else if(u>peak)peak=u
    }
    END {printf "%.1f,%.1f,%.1f",busy,peak,io}' <(echo "$oldstat") <(echo "$stat"))
  ram=$(awk '/^MemAvailable:/ {printf "%.2f",$2/1048576}' /proc/meminfo)
  watts=$(number "$rhw/power1_average")
  [[ $watts != NA ]] || watts=$(number "$rhw/power1_input")
  values=$(echo "$(number "$cpu/temp1_input") $(number "$rx/gpu_busy_percent") $(number "$rx/mem_info_vram_used") $(number "$rhw/temp1_input") $(number "$rhw/temp2_input") $(number "$rhw/temp3_input") $(number "$rhw/fan1_input") $watts" |
    awk -v m="${ram:-NA}" '
    function scale(v,s){return v=="NA"?"NA":sprintf("%.1f",v/s)}
    {OFS=",";print scale($1,1000),m,$2,scale($3,1048576),scale($4,1000),scale($5,1000),scale($6,1000),$7,scale($8,1000000)}')
  rates=$(echo "$tick $oldtick $inbytes $oldin $outbytes $oldout" |
    awk '{if(/NA/ || $1<=$2 || $3<$4 || $5<$6) print "NA,NA"; else printf "%.2f,%.2f",8*($3-$4)/($1-$2)/1000000,8*($5-$6)/($1-$2)/1000000}')
  nv=$(timeout -k 1 2 nvidia-smi -i 0 --query-gpu=utilization.gpu,utilization.encoder,utilization.decoder,memory.used,temperature.gpu,power.draw --format=csv,noheader,nounits 2>/dev/null |
    awk -F, 'NF==6{for(i=1;i<=6;i++){gsub(/ /,"",$i);printf "%s%s",i==1?"":",",($i~/^[0-9.]+$/?$i:"NA")} exit}')
  if [[ -z $nv ]]; then
    util=$(timeout -k 1 3 nvidia-smi dmon -s u -i 0 -c 1 2>/dev/null | awk '$1=="0"{print $2 "," $4 "," $5; exit}')
    info=$(timeout -k 1 2 nvidia-smi -i 0 --query-gpu=memory.used,temperature.gpu,power.draw --format=csv,noheader,nounits 2>/dev/null | awk -F, 'NF==3{gsub(/ /,"");print;exit}')
    nv="${util:-NA,NA,NA},${info:-NA,NA,NA}"
  fi
  containers=$(timeout -k 1 4 docker stats --no-stream --format '{{.Name}} {{.CPUPerc}} {{.MemUsage}}' steam-headless binhex-plexpass 2>/dev/null |
    awk '
    function mib(x){
      if(x~/GiB$/)return sprintf("%.1f",x*1024)
      if(x~/MiB$/)return sprintf("%.1f",x+0)
      if(x~/KiB$/)return sprintf("%.1f",x/1024)
      if(x~/^[0-9.]+B$/)return sprintf("%.1f",x/1048576)
      return "NA"
    }
    BEGIN{s=p="NA,NA"}
    $2~/^[0-9.]+%$/ {sub(/%/,"",$2); v=$2 "," mib($3); if($1=="steam-headless")s=v; if($1=="binhex-plexpass")p=v}
    END{print s "," p}')
  elapsed=$(awk -v a="$begin" -v b="$tick" 'BEGIN{printf "%.2f",b-a}')
  echo "$timestamp,$elapsed,$label,$cpuvals,$values,${nv:-NA,NA,NA,NA,NA,NA},$rates,$containers" >>"$file" || exit 1
  read -r now _ </proc/uptime
  delay=$(awk -v a="$tick" -v b="$now" 'BEGIN{d=5-(b-a); printf "%.2f", (d>0.1?d:0.1)}')
  [[ -e stop ]] || sleep "${delay:-5}" || sleep 5
done
