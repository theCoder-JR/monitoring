#!/bin/bash
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

ARCH=$(uname -a)

pCPU=$(grep -c "physical id" /proc/cpuinfo)
[ "$pCPU" -eq 0 ] && pCPU=1

vCPU=$(grep -c "^processor" /proc/cpuinfo)

ram_total=$(free -m | awk '$1 == "Mem:" {print $2}')
ram_use=$(free -m | awk '$1 == "Mem:" {print $3}')
ram_percent=$(free | awk '$1 == "Mem:" {printf("%.2f"), $3/$2*100}')

disk_total=$(df -BG | grep "^/dev/" | grep -v "/boot" | awk '{gsub("G",""); total += $2} END {print total}')
disk_use=$(df -BM | grep "^/dev/" | grep -v "/boot" | awk '{gsub("M",""); use += $3} END {print use}')
disk_percent=$(df -BM | grep "^/dev/" | grep -v "/boot" | awk '{gsub("M",""); use += $3; total += $2} END {printf "%d", use/total*100}')

CPUL=$(top -bn1 | grep "^%Cpu" | awk '{printf "%.1f%%", $2 + $4}')

lb=$(who -b | awk '{print $3, $4}')

lvmu=$(lsblk | grep -q "lvm" && echo yes || echo no)

ctcp=$(ss -ant state established | tail -n +2 | wc -l)

ulog=$(users | wc -w)

ip=$(hostname -I | awk '{print $1}')
mac=$(ip link show | grep "link/ether" | awk '{print $2}' | head -1)

cmds=$(journalctl _COMM=sudo -q | grep -c "COMMAND")

wall "	#Architecture: $ARCH
	#Physical CPU: $pCPU
	#vCPU: $vCPU
	#Memory Usage: $ram_use/${ram_total}MB ($ram_percent%)
	#Disk Usage: ${disk_use}MB/${disk_total}Gb ($disk_percent%)
	#CPU load: $CPUL
	#Last boot: $lb
	#LVM use: $lvmu
	#TCP Connections: $ctcp ESTABLISHED
	#User log: $ulog
	#Network: IP $ip ($mac)
	#Sudo: $cmds cmd"
