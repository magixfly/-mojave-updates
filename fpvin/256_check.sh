#timeout 60
python3 - <<'P'
import asyncio, aiohttp, json
async def main():
    async with aiohttp.ClientSession() as s:
        async with s.ws_connect("http://127.0.0.1:8080/ws") as ws:
            for _ in range(30):
                m = json.loads((await ws.receive(timeout=5)).data)
                if m.get("pi", {}).get("free_gb") is not None:
                    print("pi:", m["pi"]); return
            print("no free_gb seen, last pi:", m.get("pi"))
asyncio.run(main())
P
