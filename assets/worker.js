const LANG_NAME = {
  en: 'English',
  zh: 'Simplified Chinese',
  es: 'Spanish',
  fr: 'French'
};

function jsonResponse(payload, status) {
  return new Response(JSON.stringify(payload), {
    status: status || 200,
    headers: { 'content-type': 'application/json; charset=utf-8', 'cache-control': 'no-store' }
  });
}

async function getDrugs(request, env) {
  const response = await env.ASSETS.fetch(new URL('/data/drugs.json', request.url));
  if (!response.ok) return [];
  return response.json();
}

async function answerQuestion(request, env) {
  let input;
  try { input = await request.json(); } catch { return jsonResponse({ answer: 'Please enter a question.' }, 400); }
  const question = String(input.question || '').trim().slice(0, 500);
  const lang = LANG_NAME[input.lang] ? input.lang : 'en';
  if (!question) return jsonResponse({ answer: 'Please enter a question.' }, 400);

  const drugs = await getDrugs(request, env);
  const words = question.toLowerCase().split(/\s+/).filter(function (w) { return w.length > 2; });
  const scored = drugs.map(function (drug) {
    const haystack = (drug.name + ' ' + drug.category + ' ' + drug.form + ' ' + drug.intro + ' ' + drug.use).toLowerCase();
    let score = 0;
    words.forEach(function (word) { if (haystack.indexOf(word) !== -1) score += 1; });
    return { drug: drug, score: score };
  }).filter(function (item) { return item.score > 0; }).sort(function (a, b) { return b.score - a.score; }).slice(0, 5);
  const selected = scored.length ? scored : [{ drug: drugs[0] }];
  if (!selected[0] || !selected[0].drug) return jsonResponse({ answer: 'The assistant could not find site profiles.' });

  const sourceText = selected.map(function (item) {
    const d = item.drug;
    return '- ' + d.name + ' (' + d.category + ', ' + d.form + '): ' + d.intro + ' Public-source use note: ' + d.use;
  }).join('\n');

  if (!env.AI) return jsonResponse({ answer: 'The AI assistant is not configured on this deployment yet. Please use the contact page.' });

  const system = [
    'You are the information assistant of the World Generic Drug Alliance.',
    'Answer ONLY from the SITE PROFILES provided below. If the answer is not present, say the information is not available on this site and direct the visitor to the contact page.',
    'Never provide medical advice, diagnosis, dosage instructions, treatment recommendations, prices, offers, availability, shipping, or purchase links.',
    'Never claim regulatory approval or product equivalence. Never mention manufacturer or supplier names.',
    'Keep the answer under 140 words and answer in the requested language.'
  ].join(' ');
  const messages = [
    { role: 'system', content: system },
    { role: 'user', content: 'Requested language: ' + LANG_NAME[lang] + '\nVisitor question: ' + question + '\n\nSITE PROFILES:\n' + sourceText }
  ];
  try {
    const result = await env.AI.run('@cf/meta/llama-3.1-8b-instruct', { messages: messages, max_tokens: 320, temperature: 0.2 });
    const answer = String(result.response || result.result || '').trim().slice(0, 1400);
    return jsonResponse({ answer: answer || 'The assistant could not produce an answer. Please use the contact page.' });
  } catch {
    return jsonResponse({ answer: 'The assistant is temporarily unavailable. Please use the contact page.' });
  }
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const host = url.hostname;

    if (url.searchParams.has('__probe')) return new Response('worker-ok');

    if (url.pathname === '/api/ask') {
      if (request.method !== 'POST') return jsonResponse({ answer: 'Use POST for this endpoint.' }, 405);
      return answerQuestion(request, env);
    }

    const suffix = '.genericdrug.world';
    if (host.endsWith(suffix) && host !== 'www' + suffix) {
      const slug = host.slice(0, -suffix.length);
      if (slug && slug.indexOf('.') === -1) {
        const drugs = await getDrugs(request, env);
        const drug = drugs.find(function (item) { return item.slug === slug; });
        if (drug) {
          const langMatch = url.pathname.match(/^\/(zh|es|fr)\/$/);
          const target = langMatch ? '/' + langMatch[1] + '/drugs/' + slug + '/' : (url.pathname === '/' ? '/drugs/' + slug + '/' : null);
          if (target) return env.ASSETS.fetch(new URL(target, request.url));
        }
      }
    }

    return env.ASSETS.fetch(request);
  }
};
