// Headlines and article text for the daily current-affairs file.
//   node src/news.js list            newest items of every feed, with links
//   node src/news.js read <url> ...  plain text of the articles
// Pages are information to check facts with; the app gets our own wording.
const FEEDS = {
  odisha: 'https://www.thehindu.com/news/national/odisha/feeder/default.rss',
  odishabytes: 'https://odishabytes.com/feed/',
  india: 'https://www.thehindu.com/news/national/feeder/default.rss',
  economy: 'https://www.thehindu.com/business/Economy/feeder/default.rss',
  science: 'https://www.thehindu.com/sci-tech/science/feeder/default.rss',
  sports: 'https://www.thehindu.com/sport/feeder/default.rss',
  world: 'https://www.thehindu.com/news/international/feeder/default.rss',
};
const HOSTS = /^https:\/\/([a-z0-9-]+\.)*(thehindu\.com|odishabytes\.com|gov\.in|nic\.in)\//;

export function clean(s) {
  return String(s ?? '')
    .replace(/<!\[CDATA\[|\]\]>/g, '')
    .replace(/<(script|style)[\s\S]*?<\/\1>/g, ' ')
    .replace(/<[^>]+>/g, ' ')
    .replace(/&#(\d+);/g, (_, n) => String.fromCodePoint(Number(n)))
    .replace(/&nbsp;/g, ' ').replace(/&quot;/g, '"').replace(/&amp;/g, '&')
    .replace(/\s+/g, ' ')
    .trim();
}

export function items(xml) {
  return [...xml.matchAll(/<item>([\s\S]*?)<\/item>/g)].map(([, m]) => {
    const g = (n) => clean((m.match(new RegExp(`<${n}[^>]*>([\\s\\S]*?)</${n}>`)) ?? [])[1]);
    return { date: g('pubDate').slice(5, 16), title: g('title'), link: g('link'), text: g('description').slice(0, 160) };
  });
}

const get = async (url) => {
  const r = await fetch(url, { headers: { 'user-agent': 'Mozilla/5.0' }, signal: AbortSignal.timeout(25000) });
  if (!r.ok) throw new Error(`HTTP ${r.status}`);
  return r.text();
};

if (process.argv[1]?.endsWith('news.js')) {
  const [cmd, ...urls] = process.argv.slice(2);
  const jobs = cmd === 'read'
    ? urls.map((u) => [u, async () => {
        if (!HOSTS.test(u)) throw new Error('not one of the known sites');
        const p = [...(await get(u)).matchAll(/<p[^>]*>([\s\S]*?)<\/p>/g)].map((m) => clean(m[1])).filter((t) => t.length > 60 && !/Subscri|newsletter|Unlock these|Ramya Kannan|View From India|^First Day|^Today's Cache|^Data Point|Books of the week|Comments have to be/i.test(t));
        return p.join('\n').slice(0, 2600);
      }])
    : Object.entries(FEEDS).map(([k, u]) => [k, async () =>
        items(await get(u)).slice(0, 25).map((i) => `- ${i.date} ${i.title} | ${i.text} | ${i.link}`).join('\n')]);
  const out = await Promise.all(jobs.map(async ([k, f]) => `\n== ${k}\n${await f().catch((e) => `failed: ${e.message}`)}`));
  console.log(out.join('\n'));
}
