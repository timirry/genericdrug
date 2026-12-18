const LANG_NAME = {
  en: 'English',
  zh: 'Simplified Chinese',
  es: 'Spanish',
  fr: 'French',
  de: 'German',
  pt: 'Portuguese',
  it: 'Italian',
  ja: 'Japanese',
  ar: 'Arabic',
  ru: 'Russian'
};

function jsonResponse(payload, status) {
  return new Response(JSON.stringify(payload), {
    status: status || 200,
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'no-store'
    }
  });
}

export async function onRequestPost(context) {
  try {
    const { request, env } = context;
    const input = await request.json();
    const question = String(input.question || '').trim().slice(0, 500);
    const lang = LANG_NAME[input.lang] ? input.lang : 'en';

    if (!question) {
      return jsonResponse({ answer: 'Please enter a question.' }, 400);
    }

    const dataResponse = await fetch(new URL('/data/drugs.json', request.url));
    const drugs = await dataResponse.json();
    const words = question.toLowerCase().split(/\s+/).filter(function (w) { return w.length > 2; });

    const scored = drugs.map(function (drug) {
      const haystack = (drug.name + ' ' + drug.category + ' ' + drug.form + ' ' + drug.intro + ' ' + drug.use).toLowerCase();
      let score = 0;
      words.forEach(function (word) {
        if (haystack.indexOf(word) !== -1) score += 1;
      });
      return { drug: drug, score: score };
    }).filter(function (item) {
      return item.score > 0;
    }).sort(function (a, b) {
      return b.score - a.score;
    }).slice(0, 5);

    const selected = scored.length ? scored : [{ drug: drugs[0] }];
    const sourceText = selected.map(function (item) {
      const d = item.drug;
      return '- ' + d.name + ' (' + d.category + ', ' + d.form + '): ' + d.intro + ' Public-source use note: ' + d.use;
    }).join('\n');

    const system = [
      'You are the information assistant of the World Generic Drug Alliance, a Hong Kong-registered not-for-profit public-interest information resource.',
      'Answer ONLY from the SITE PROFILES provided below. If the profiles do not contain the answer, say that the information is not available on this site and direct the visitor to the contact page.',
      'Never provide medical advice, diagnosis, dosage instructions, treatment recommendations, prices, quotations, offers, availability, shipping, or purchase links.',
      'Never claim regulatory approval, equivalence between products, or that a medicine is safe or effective for the visitor.',
      'Never invent a medicine name, manufacturer, or source. Do not mention any manufacturer or supplier name.',
      'Keep the answer under 140 words. Be neutral and factual.',
      'Always write the entire answer in the requested language and nothing else. Do not echo the prompt, labels or the phrase "SITE PROFILES".',
      'End with this exact sentence as the final line: Based on public-source profiles on genericdrug.world.'
    ].join(' ');

    const messages = [
      { role: 'system', content: system },
      { role: 'user', content: 'Requested language: ' + LANG_NAME[lang] + '\nVisitor question: ' + question + '\n\nSITE PROFILES:\n' + sourceText }
    ];

    if (!env.AI) {
      return jsonResponse({ answer: 'The AI assistant is not configured on this deployment yet. Please use the contact page.' });
    }

    const result = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
      messages: messages,
      max_tokens: 320,
      temperature: 0.2
    });

    const answer = String(result.response || result.result || '').trim().slice(0, 1400);
    return jsonResponse({ answer: answer || 'The assistant could not produce an answer. Please use the contact page.' });
  } catch (error) {
    return jsonResponse({ answer: 'The assistant is temporarily unavailable. Please use the contact page.' });
  }
}
