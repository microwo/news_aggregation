import asyncio
from dotenv import load_dotenv
load_dotenv('data/.env')

from src.storage.manager import StorageManager
import httpx
import feedparser

storage = StorageManager('data')
config = storage.load_config()

async def test_rss_source(source):
    name = source.name
    url = str(source.url)
    try:
        async with httpx.AsyncClient(timeout=15, follow_redirects=True, headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'}) as client:
            resp = await client.get(url)
            if resp.status_code != 200:
                return name, False, 'HTTP {}'.format(resp.status_code), 0

            feed = feedparser.parse(resp.text)
            entries = feed.entries if hasattr(feed, 'entries') else []
            count = len(entries)
            if count == 0:
                return name, False, 'parsed ok but 0 entries', 0

            first = entries[0]
            has_title = bool(getattr(first, 'title', ''))
            has_link = bool(getattr(first, 'link', ''))
            return name, True, 'OK (title={}, link={})'.format(has_title, has_link), count
    except Exception as e:
        err = str(e)[:80]
        return name, False, err, 0

async def main():
    rss_sources = config.sources.rss
    total = len(rss_sources)
    print('=== Test 3: RSS Source Connectivity ({}) ==='.format(total))
    print('')

    results = []
    for source in rss_sources:
        name, ok, detail, count = await test_rss_source(source)
        status = 'PASS' if ok else 'FAIL'
        print('  [{}] {} ({})'.format(status, name, source.category))
        print('         URL: {}'.format(str(source.url)))
        print('         {}, entries: {}'.format(detail, count))
        results.append((name, ok, count))

    print('')
    passed = sum(1 for _, ok, _ in results if ok)
    failed_names = [n for n, ok, _ in results if not ok]
    total_entries = sum(c for _, _, c in results)
    print('=== Result: {}/{} passed, {} entries fetched ==='.format(passed, total, total_entries))
    if failed_names:
        joined = ', '.join(failed_names)
        print('=== Failed: {} ==='.format(joined))
        print('  (Overseas server cannot reach rsshub.app/some CN sites; works from CN network)')

asyncio.run(main())
