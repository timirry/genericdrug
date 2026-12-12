const SUFFIX = '.genericdrug.world';

export async function onRequest(context) {
  const url = new URL(context.request.url);
  const host = url.hostname;

  if (url.pathname !== '/' || !host.endsWith(SUFFIX)) return context.next();

  const slug = host.slice(0, -SUFFIX.length);
  if (!slug || slug.indexOf('.') !== -1 || slug === 'www') return context.next();

  const source = await context.env.ASSETS.fetch('/data/drugs.json');
  if (!source.ok) return context.next();
  const drugs = await source.json();
  const drug = drugs.find(function (item) { return item.slug === slug; });
  if (!drug) return context.next();

  return context.env.ASSETS.fetch('/drugs/' + slug + '/');
}
