const LANG_NAME = {
  en: 'English', zh: 'Simplified Chinese', es: 'Spanish', fr: 'French',
  de: 'German', pt: 'Portuguese', it: 'Italian', ja: 'Japanese',
  ar: 'Arabic', ru: 'Russian'
};

const CONTACT_EMAIL = 'timirry@foxmail.com';
const CONTACT_PAGE = '/contact/';
const MODEL = '@cf/meta/llama-3.3-70b-instruct-fp8-fast';

const SOURCE_LINE = {
  en: 'Based on public-source profiles on genericdrug.world.',
  zh: '基于 genericdrug.world 的公开来源档案。',
  es: 'Basado en perfiles de fuentes públicas en genericdrug.world.',
  fr: 'Basé sur des profils de sources publiques sur genericdrug.world.',
  de: 'Basierend auf Profilen aus öffentlichen Quellen auf genericdrug.world.',
  pt: 'Com base em perfis de fontes públicas em genericdrug.world.',
  it: 'Basato su profili di fonti pubbliche su genericdrug.world.',
  ja: 'genericdrug.world の公開情報源によるプロファイルに基づきます。',
  ar: 'بناءً على ملفات من مصادر عامة على genericdrug.world.',
  ru: 'На основе профилей из открытых источников на genericdrug.world.'
};

const CONTACT_LINE = {
  en: 'Questions about this information? Email us or use the contact page.',
  zh: '对以上信息有疑问？欢迎发邮件或通过联系页面联系我们。',
  es: '¿Preguntas sobre esta información? Escríbanos o use la página de contacto.',
  fr: 'Des questions sur ces informations ? Écrivez-nous ou utilisez la page de contact.',
  de: 'Fragen zu diesen Informationen? Schreiben Sie uns oder nutzen Sie die Kontaktseite.',
  pt: 'Dúvidas sobre estas informações? Envie-nos um e-mail ou use a página de contacto.',
  it: 'Domande su queste informazioni? Scrivici o usa la pagina di contatto.',
  ja: 'この情報についてご質問がありますか？メールまたはお問い合わせページからご連絡ください。',
  ar: 'هل لديك أسئلة حول هذه المعلومات؟ راسلنا أو استخدم صفحة الاتصال.',
  ru: 'Есть вопросы по этой информации? Напишите нам или используйте страницу контактов.'
};

const CONTACT_LABEL = {
  en: 'Email us', zh: '发邮件给我们', es: 'Enviar correo', fr: 'Nous écrire',
  de: 'E-Mail senden', pt: 'Enviar e-mail', it: 'Invia email', ja: 'メールを送る',
  ar: 'أرسل بريدًا', ru: 'Написать нам'
};

const MISSING_LINE = {
  en: 'That information is not available on this site. Please contact us for general questions.',
  zh: '本站暂无该信息。如有一般性问题，请联系我们。',
  es: 'Esa información no está disponible en este sitio. Contáctenos para preguntas generales.',
  fr: 'Ces informations ne sont pas disponibles sur ce site. Contactez-nous pour des questions générales.',
  de: 'Diese Informationen sind auf dieser Website nicht verfügbar. Bitte kontaktieren Sie uns bei allgemeinen Fragen.',
  pt: 'Essa informação não está disponível neste site. Contacte-nos para questões gerais.',
  it: 'Queste informazioni non sono disponibili su questo sito. Contattaci per domande generali.',
  ja: 'この情報は本サイトには掲載されていません。一般的なご質問はお問い合わせください。',
  ar: 'هذه المعلومات غير متوفرة على هذا الموقع. يرجى الاتصال بنا للأسئلة العامة.',
  ru: 'Этой информации нет на этом сайте. Пожалуйста, свяжитесь с нами по общим вопросам.'
};

const ERROR_LINE = {
  en: 'The assistant is temporarily unavailable. Please email us or use the contact page.',
  zh: '助手暂时不可用。请发邮件或通过联系页面联系我们。',
  es: 'El asistente no está disponible temporalmente. Escríbanos o use la página de contacto.',
  fr: "L'assistant est temporairement indisponible. Écrivez-nous ou utilisez la page de contact.",
  de: 'Der Assistent ist vorübergehend nicht verfügbar. Bitte schreiben Sie uns oder nutzen Sie die Kontaktseite.',
  pt: 'O assistente está temporariamente indisponível. Envie-nos um e-mail ou use a página de contacto.',
  it: "L'assistente è temporaneamente non disponibile. Scrivici o usa la pagina di contatto.",
  ja: 'アシスタントは一時的に利用できません。メールまたはお問い合わせページからご連絡ください。',
  ar: 'المساعد غير متاح حاليًا. راسلنا أو استخدم صفحة الاتصال.',
  ru: 'Помощник временно недоступен. Напишите нам или используйте страницу контактов.'
};

const STOPWORDS = new Set([
  'the', 'and', 'for', 'with', 'that', 'this', 'from', 'are', 'was', 'were', 'what',
  'which', 'where', 'when', 'who', 'how', 'why', 'does', 'did', 'can', 'could', 'is',
  'about', 'please', 'info', 'information', 'generic', 'medicine', 'medicines', 'site',
  'there', 'their', 'have', 'has', 'been', 'into', 'your', 'our', 'not', 'any', 'all',
  'una', 'los', 'las', 'del', 'para', 'con', 'por', 'que', 'como', 'des', 'les', 'est',
  'und', 'der', 'die', 'das', 'von', 'mit', 'ist', 'was', 'der', 'ein', 'eine',
  'der', 'die', 'das', 'und', 'für', 'von', 'mit', 'ist', 'sind', 'wie', 'was'
]);

const answerCache = new Map();
const rateBuckets = new Map();

function jsonResponse(payload, status) {
  return new Response(JSON.stringify(payload), {
    status: status || 200,
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'no-store'
    }
  });
}

function contactBlock(lang) {
  return {
    email: CONTACT_EMAIL,
    page: CONTACT_PAGE,
    label: CONTACT_LABEL[lang] || CONTACT_LABEL.en,
    line: CONTACT_LINE[lang] || CONTACT_LINE.en
  };
}

function finalise(answer, lang, citations, mode) {
  return {
    answer: String(answer).trim() + '\n' + (SOURCE_LINE[lang] || SOURCE_LINE.en) + '\n' + contactBlock(lang).line,
    citations: citations || [],
    mode: mode || 'llm',
    contact: contactBlock(lang)
  };
}

function normalise(text) {
  return String(text || '').toLowerCase().replace(/[^\p{L}\p{N}\s]+/gu, ' ').replace(/\s+/g, ' ').trim();
}

function tokenise(text) {
  return normalise(text).split(' ').filter(function (w) {
    return w.length >= 3 && !STOPWORDS.has(w);
  });
}

function overlap(queryTokens, targetText) {
  const target = normalise(targetText);
  if (!target || !queryTokens.length) return 0;
  let hits = 0;
  const seen = new Set();
  queryTokens.forEach(function (t) {
    if (!seen.has(t) && target.includes(t)) {
      seen.add(t);
      hits += 1;
    }
  });
  return hits;
}

function findCuratedFaq(faqs, question, lang) {
  const qNorm = normalise(question);
  const qTokens = tokenise(question);
  if (!qNorm) return null;
  let best = null;
  let bestScore = 0;
  for (const item of faqs) {
    const local = (item.i18n && item.i18n[lang]) || null;
    const q = local ? local.q : item.q;
    const a = local ? local.a : item.a;
    const qn = normalise(q);
    let score = overlap(qTokens, q) * 2;
    if (qn && (qNorm === qn || qNorm.includes(qn))) score += 10;
    if (qTokens.length >= 2 && overlap(qTokens, a) >= 2) score += 1;
    if (score > bestScore) {
      bestScore = score;
      best = { q: q, a: a, url: item.url, sourceName: item.sourceName, sourceUrl: item.sourceUrl, lang: local ? lang : 'en' };
    }
  }
  if (bestScore < 3) return null;
  if (best.lang === 'en' && lang !== 'en') return null;
  return best;
}

function buildCorpus(drugs, seo, conditions, faqs) {
  const corpus = [];
  for (const d of drugs) {
    corpus.push({
      title: d.name,
      text: [d.name, d.category, d.form, d.intro, d.use].join(' '),
      url: '/drugs/' + d.slug + '/',
      sourceName: d.sourceName || '',
      sourceUrl: d.sourceUrl || ''
    });
  }
  for (const slug of Object.keys(seo)) {
    const s = seo[slug];
    if (s && (s.answer || s.context)) {
      corpus.push({
        title: s.h1 || s.title || slug,
        text: [slug.replace(/-/g, ' '), s.answer || '', s.context || '', (s.topics || []).join(' ')].join(' '),
        url: '/drugs/' + slug + '/',
        sourceName: s.sourceName || '',
        sourceUrl: s.sourceUrl || ''
      });
    }
  }
  for (const c of conditions) {
    const text = [c.h1, c.intro, c.answer || '', c.description || '', (c.topics || []).join(' ')]
      .concat((c.sections || []).map(function (s) { return (s.h || '') + ' ' + (s.p || ''); })).join(' ');
    corpus.push({
      title: c.h1,
      text: text,
      url: '/conditions/' + c.slug + '/',
      sourceName: c.sourceName || '',
      sourceUrl: c.sourceUrl || ''
    });
  }
  if (Array.isArray(faqs)) {
    const byUrl = {};
    for (const f of faqs) {
      const key = f.url && String(f.url).startsWith('/faq/') ? String(f.url) : '';
      if (!key) continue;
      if (!byUrl[key]) byUrl[key] = { title: '', parts: [], sourceName: '', sourceUrl: '' };
      byUrl[key].title = f.group === 'drug' ? key.split('/')[2].replace(/-/g, ' ') : (f.q || byUrl[key].title);
      byUrl[key].parts.push((f.q || '') + ' ' + (f.a || ''));
      if (!byUrl[key].sourceUrl && f.sourceUrl) {
        byUrl[key].sourceName = f.sourceName || '';
        byUrl[key].sourceUrl = String(f.sourceUrl);
      }
    }
    for (const url of Object.keys(byUrl)) {
      const entry = byUrl[url];
      corpus.push({
        title: 'FAQ: ' + entry.title,
        text: entry.parts.join(' '),
        url: url,
        sourceName: entry.sourceName,
        sourceUrl: entry.sourceUrl
      });
    }
  }
  return corpus;
}

function selectProfiles(corpus, question) {
  const qNorm = normalise(question);
  const qTokens = tokenise(question);
  const scored = corpus.map(function (entry) {
    const titleNorm = normalise(entry.title);
    let score = overlap(qTokens, entry.title) * 4;
    if (titleNorm && qNorm.includes(titleNorm)) score += 12;
    score += overlap(qTokens, entry.text);
    return { entry: entry, score: score };
  }).filter(function (item) { return item.score >= 2; })
    .sort(function (a, b) { return b.score - a.score; }).slice(0, 6);
  return scored.map(function (item) { return item.entry; });
}

function isDegenerate(text) {
  if (!text || text.length < 20) return true;
  if (/[\uFFFD]/.test(text)) return true;
  if (/(.{8,})\1{3,}/.test(text)) return true;
  const words = text.toLowerCase().split(/\s+/).filter(Boolean);
  if (words.length > 20) {
    const unique = new Set(words).size;
    if (unique / words.length < 0.35) return true;
  }
  if (/[\u4e00-\u9fff]/.test(text)) {
    if (/(.{4,})\1{2,}/.test(text)) return true;
    const chars = text.replace(/\s+/g, '');
    const unique = new Set(chars).size;
    if (chars.length > 40 && unique / chars.length < 0.18) return true;
  }
  return false;
}

function rateLimited(request) {
  const ip = request.headers.get('cf-connecting-ip') || 'unknown';
  const now = Date.now();
  const bucket = rateBuckets.get(ip) || { count: 0, reset: now + 60000 };
  if (now > bucket.reset) { bucket.count = 0; bucket.reset = now + 60000; }
  bucket.count += 1;
  rateBuckets.set(ip, bucket);
  if (rateBuckets.size > 2000) rateBuckets.clear();
  return bucket.count > 40;
}

export async function onRequestPost(context) {
  try {
    const { request, env } = context;
    const input = await request.json();
    const question = String(input.question || '').trim().slice(0, 500);
    const lang = LANG_NAME[input.lang] ? input.lang : 'en';

    if (!question) {
      return jsonResponse({ answer: MISSING_LINE[lang] || MISSING_LINE.en, citations: [], mode: 'empty', contact: contactBlock(lang) }, 400);
    }
    if (rateLimited(request)) {
      return jsonResponse({ answer: ERROR_LINE[lang] || ERROR_LINE.en, citations: [], mode: 'rate_limit', contact: contactBlock(lang) }, 429);
    }

    const cacheKey = lang + '|' + normalise(question);
    const cached = answerCache.get(cacheKey);
    if (cached && Date.now() - cached.time < 600000) {
      return jsonResponse(cached.payload);
    }

    const base = new URL(request.url);
    const load = async function (path) {
      const r = await fetch(new URL(path, base));
      return r.ok ? r.json() : [];
    };
    const [faqs, drugs, seoObj, conditions] = await Promise.all([
      load('/data/assistant-faq.json'),
      load('/data/drugs.json'),
      load('/data/seo.json'),
      load('/data/conditions.json')
    ]);

    // 1) Deterministic curated answer first: zero hallucination, real citations.
    const curated = findCuratedFaq(Array.isArray(faqs) ? faqs : [], question, lang);
    if (curated) {
      const citations = [];
      if (curated.url) citations.push({ title: curated.q, url: curated.url });
      if (curated.sourceUrl && /^https?:\/\//.test(curated.sourceUrl)) {
        citations.push({ title: curated.sourceName || 'Public regulatory source', url: curated.sourceUrl });
      }
      const payload = finalise(curated.a, lang, citations, 'curated');
      answerCache.set(cacheKey, { time: Date.now(), payload: payload });
      if (answerCache.size > 300) answerCache.clear();
      return jsonResponse(payload);
    }

    // 2) Grounded LLM answer from expanded, scored profiles.
    const seo = seoObj && typeof seoObj === 'object' ? seoObj : {};
    const corpus = buildCorpus(
      Array.isArray(drugs) ? drugs : [],
      seo,
      Array.isArray(conditions) ? conditions : [],
      Array.isArray(faqs) ? faqs : []
    );
    const selected = selectProfiles(corpus, question);

    if (!env.AI) {
      return jsonResponse(finalise(ERROR_LINE[lang] || ERROR_LINE.en, lang, [], 'ai_unavailable'));
    }
    if (!selected.length) {
      return jsonResponse(finalise(MISSING_LINE[lang] || MISSING_LINE.en, lang, [{ title: 'Frequently asked questions', url: '/faq/' }], 'not_found'));
    }

    const sourceText = selected.map(function (s, i) {
      return '[' + (i + 1) + '] ' + s.title + ': ' + s.text.slice(0, 650);
    }).join('\n');

    const system = [
      'You are the information assistant of the World Generic Drug Alliance, a Hong Kong-registered not-for-profit public-interest information resource.',
      'Answer the visitor question DIRECTLY using ONLY the numbered SITE PROFILES below. The profiles below were selected because they match the question; do NOT reply that the information is unavailable when a profile contains relevant facts.',
      'If the profiles genuinely do not contain the answer, say exactly: NOT_AVAILABLE',
      'Never provide medical advice, diagnosis, dosage instructions, treatment recommendations, prices, quotations, offers, availability, shipping, or purchase links.',
      'Never claim regulatory approval, equivalence between products, or that a medicine is safe or effective for the visitor.',
      'Never invent a medicine name, manufacturer, or source. Do not mention any manufacturer or supplier name.',
      'Keep the answer under 120 words, factual and neutral, with no bullet lists or headings.',
      'Write the entire answer in the requested language only. Do not echo the prompt, labels, numbers or the phrase "SITE PROFILES".',
      'Do NOT add any source note, contact invitation, email address or sign-off; those are appended automatically.'
    ].join(' ');

    const result = await env.AI.run(MODEL, {
      messages: [
        { role: 'system', content: system },
        { role: 'user', content: 'Requested language: ' + LANG_NAME[lang] + '\nVisitor question: ' + question + '\n\nSITE PROFILES:\n' + sourceText }
      ],
      max_tokens: 360,
      temperature: 0.1,
      frequency_penalty: 0.5
    });

    let raw = String(result.response || result.result || '')
      .replace(/<think>[\s\S]*?<\/think>/gi, '').trim().slice(0, 1400)
      .replace(/^(?:\d+[.)]\s*|[-*]\s+)+/, '').trim();
    const citations = selected.slice(0, 2).map(function (s) { return { title: s.title, url: s.url }; });
    const tierA = selected.find(function (s) { return s.sourceUrl && /^https?:\/\//.test(s.sourceUrl); });
    if (tierA) citations.push({ title: tierA.sourceName || 'Public regulatory source', url: tierA.sourceUrl });

    if (!raw || /NOT_AVAILABLE/i.test(raw) || isDegenerate(raw)) {
      const payload = finalise(MISSING_LINE[lang] || MISSING_LINE.en, lang, [{ title: 'Frequently asked questions', url: '/faq/' }], 'not_found');
      answerCache.set(cacheKey, { time: Date.now(), payload: payload });
      return jsonResponse(payload);
    }

    const payload = finalise(raw, lang, citations, 'llm');
    answerCache.set(cacheKey, { time: Date.now(), payload: payload });
    if (answerCache.size > 300) answerCache.clear();
    return jsonResponse(payload);
  } catch (error) {
    return jsonResponse(finalise(ERROR_LINE.en, 'en', [], 'error'));
  }
}
