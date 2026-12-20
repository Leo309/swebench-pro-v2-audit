#!/usr/bin/env python3
"""Tiny TCP forwarder: exposes a loopback-only HTTPS proxy on the docker bridge
so task containers on the default bridge network can reach the internet.
Usage: proxy_forward.py LISTEN_IP LISTEN_PORT TARGET_IP TARGET_PORT"""
import asyncio, sys

async def pipe(r, w):
    try:
        while (d := await r.read(65536)):
            w.write(d); await w.drain()
    except Exception:
        pass
    finally:
        try: w.close()
        except Exception: pass

async def handle(r, w, tip, tport):
    try:
        r2, w2 = await asyncio.open_connection(tip, tport)
    except Exception:
        w.close(); return
    await asyncio.gather(pipe(r, w2), pipe(r2, w))

async def main():
    lip, lport, tip, tport = sys.argv[1], int(sys.argv[2]), sys.argv[3], int(sys.argv[4])
    srv = await asyncio.start_server(lambda r, w: handle(r, w, tip, tport), lip, lport)
    async with srv:
        await srv.serve_forever()

asyncio.run(main())
