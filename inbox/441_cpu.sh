#nobox
uptime; vcgencmd measure_temp; vcgencmd get_throttled
ps -eo pid,pcpu,pmem,etime,args --sort=-pcpu | head -12 | cut -c1-160
