const ORIGIN = 'https://generic-drug.pages.dev';
const SUFFIX = '.genericdrug.world';

export async function onRequest(context) {
  const url = new URL(context.request.url);
  const host = url.hostname;

  if (url.pathname !== '/' || !host.endsWith(SUFFIX)) return context.next();

  const slug = host.slice(0, -SUFFIX.length);
  if (!slug || slug.indexOf('.') !== -1 || slug === 'www') return context.next();

  const debug = await fetch(ORIGIN + '/data/drugs.json');
  const debugDrugs = await debug.json();
  return new Response('DEBUG host=' + host + ' slug=' + slug + ' found=' + debugDrugs.some(function (d) { return d.slug === slug; }));

  const source = await fetch(ORIGIN + '/data/drugs.json');
  if (!source.ok) return context.next();
  const drugs = await source.json();
  const drug = drugs.find(function (item) { return item.slug === slug; });
  if (!drug) return context.next();

  const response = await fetch(ORIGIN + '/drugs/' + slug + '/index.html');
  const headers = new Headers();
  headers.set('content-type', response.headers.get('content-type') || 'text/html; charset=utf-8');
  return new Response(response.body, { status: response.status, headers: headers });
}
