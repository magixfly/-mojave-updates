#nobox
sleep 5
curl -s -m 5 http://127.0.0.1:8080/api/sys | python3 -c "import sys,json;d=json.load(sys.stdin);print({k:d[k] for k in d if 'esp' in k.lower() or k in ('hw','ver')})" 2>&1 | head -c 600; echo
curl -s -m 5 http://127.0.0.1:8080/api/state | python3 -c "import sys,json;d=json.load(sys.stdin);print({k:(d[k] if not isinstance(d[k],(list,dict)) else str(d[k])[:200]) for k in d if any(x in k.lower() for x in ('esp','hw','link','src'))})" 2>&1 | head -c 700; echo
grep -iE "esp|version|1\.6" ~/Bodenstation/server.log | tail -5 | cut -c1-200
