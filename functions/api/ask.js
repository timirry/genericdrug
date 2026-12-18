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

const CONTACT_EMAIL = 'timirry@foxmail.com';
const CONTACT_PAGE = '/contact/';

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

function finalise(answer, lang) {
  return {
    answer: String(answer).trim() + '\n' + (SOURCE_LINE[lang] || SOURCE_LINE.en) + '\n' + contactBlock(lang).line,
    contact: contactBlock(lang)
  };
}

export async function onRequestPost(context) {
  try {
    const { request, env } = context;
    const input = await request.json();
    const question = String(input.question || '').trim().slice(0, 500);
    const lang = LANG_NAME[input.lang] ? input.lang : 'en';

    if (!question) {
      return jsonResponse({ answer: MISSING_LINE[lang] || MISSING_LINE.en, contact: contactBlock(lang) }, 400);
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
      'Answer ONLY from the SITE PROFILES provided below. If the profiles do not contain the answer, say that the information is not available on this site.',
      'Never provide medical advice, diagnosis, dosage instructions, treatment recommendations, prices, quotations, offers, availability, shipping, or purchase links.',
      'Never claim regulatory approval, equivalence between products, or that a medicine is safe or effective for the visitor.',
      'Never invent a medicine name, manufacturer, or source. Do not mention any manufacturer or supplier name.',
      'Keep the answer under 130 words. Be neutral and factual.',
      'Always write the entire answer in the requested language and nothing else. Do not echo the prompt, labels or the phrase "SITE PROFILES".',
      'Do NOT add any source note, contact invitation, email address or sign-off; those are appended automatically by the site and must not be repeated.'
    ].join(' ');

    const messages = [
      { role: 'system', content: system },
      { role: 'user', content: 'Requested language: ' + LANG_NAME[lang] + '\nVisitor question: ' + question + '\n\nSITE PROFILES:\n' + sourceText }
    ];

    if (!env.AI) {
      return jsonResponse({ answer: ERROR_LINE[lang] || ERROR_LINE.en, contact: contactBlock(lang) });
    }

    const result = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
      messages: messages,
      max_tokens: 320,
      temperature: 0.2
    });

    const raw = String(result.response || result.result || '').trim().slice(0, 1400);
    if (!raw) {
      return jsonResponse({ answer: ERROR_LINE[lang] || ERROR_LINE.en, contact: contactBlock(lang) });
    }
    return jsonResponse(finalise(raw, lang));
  } catch (error) {
    return jsonResponse({ answer: ERROR_LINE.en, contact: contactBlock('en') });
  }
}
