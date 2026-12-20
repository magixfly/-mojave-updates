#timeout 60
echo "status pi: $(curl -s -m 5 http://127.0.0.1:8080/api/status | python3 -c 'import sys,json; print(json.load(sys.stdin).get("pi"))')"
echo "t0: $(curl -s -m 5 -X POST -H 'X-FPV: 1' 'http://127.0.0.1:8080/api/demo_clip?only_t0=1&t0=1')"
