import asyncio
from playwright.async_api import async_playwright
async def main():
  async with async_playwright() as p:
    b=await p.chromium.launch(executable_path="/usr/bin/google-chrome",args=["--allow-file-access-from-files"])
    pg=await b.new_page(viewport={"width":1920,"height":1080})
    await pg.goto("file:///home/claude/art/art.html"); await pg.wait_for_timeout(800)
    for i,ext in [("icon","png"),("t1","jpg"),("t2","jpg"),("t3","jpg")]:
      el=await pg.query_selector("#"+i)
      await el.screenshot(path=f"/home/claude/art/{i}.{ext}",type="png" if ext=="png" else "jpeg",quality=None if ext=="png" else 88)
    await b.close()
asyncio.run(main())
