#nobox
curl -s -m 5 http://127.0.0.1:8080/api/status | head -c 600; echo
ls -la /dev/ttyACM* 2>&1
ls ~/fl.sh ~/st.sh 2>&1; nmcli -t -f NAME,AUTOCONNECT,AUTOCONNECT-PRIORITY con show 2>/dev/null | head
