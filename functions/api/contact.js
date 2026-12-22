// Enquiry form endpoint. Validates input, sends email via Resend, returns JSON.
// Secrets (Cloudflare Pages -> Settings -> Environment variables):
//   RESEND_API_KEY  - your Resend API key (re_...)
//   CONTACT_FROM    - verified sender, e.g. "World Generic Drug Alliance <info@genericdrug.world>"
//   CONTACT_TO      - destination mailbox, default timirry@foxmail.com
// Optional KV binding "ENQUIRY_COUNTER" enables submission counting.

const DEFAULT_TO = 'timirry@foxmail.com';
const DEFAULT_FROM = 'World Generic Drug Alliance <onboarding@resend.dev>';
const MAX_LEN = { name: 120, email: 160, organisation: 160, enquiry_type: 120, message: 4000 };

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Cache-Control': 'no-store',
      'Access-Control-Allow-Origin': '*'
    }
  });
}

function esc(s) {
  return String(s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
}

function validEmail(s) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(s) && s.length <= 160;
}

export async function onRequestOptions() {
  return new Response(null, {
    status: 204,
    headers: {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'POST, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type'
    }
  });
}

export async function onRequestPost({ request, env }) {
  let data;
  try {
    data = await request.json();
  } catch {
    return json({ ok: false, error: 'invalid_json' }, 400);
  }

  // Honeypot: silently accept but do not send.
  if (data._honey) return json({ ok: true });

  const name = (data.name || '').toString().trim();
  const email = (data.email || '').toString().trim();
  const organisation = (data.organisation || '').toString().trim();
  const enquiry_type = (data.enquiry_type || '').toString().trim();
  const message = (data.message || '').toString().trim();
  const lang = (data.lang || 'en').toString().slice(0, 10);

  if (!name || name.length > MAX_LEN.name) return json({ ok: false, error: 'bad_name' }, 400);
  if (!validEmail(email)) return json({ ok: false, error: 'bad_email' }, 400);
  if (!message || message.length > MAX_LEN.message) return json({ ok: false, error: 'bad_message' }, 400);
  if (organisation.length > MAX_LEN.organisation) return json({ ok: false, error: 'bad_organisation' }, 400);
  if (enquiry_type.length > MAX_LEN.enquiry_type) return json({ ok: false, error: 'bad_type' }, 400);

  // Very small rate guard: reject if same content posted within a short window (KV optional).
  const now = Date.now();
  if (env.ENQUIRY_COUNTER) {
    try {
      const key = 'last:' + email.toLowerCase();
      const last = Number(await env.ENQUIRY_COUNTER.get(key) || 0);
      if (last && now - last < 30000) return json({ ok: false, error: 'too_soon' }, 429);
      await env.ENQUIRY_COUNTER.put(key, String(now), { expirationTtl: 120 });
      const day = new Date(now).toISOString().slice(0, 10);
      for (const k of ['total', 'day:' + day, 'type:' + enquiry_type]) {
        const c = Number(await env.ENQUIRY_COUNTER.get(k) || 0);
        await env.ENQUIRY_COUNTER.put(k, String(c + 1));
      }
    } catch { /* counting is best-effort */ }
  }

  const key = env.RESEND_API_KEY;
  if (!key) return json({ ok: false, error: 'server_not_configured' }, 500);

  const to = (env.CONTACT_TO || DEFAULT_TO).trim();
  const from = (env.CONTACT_FROM || DEFAULT_FROM).trim();
  const subject = '[' + lang.toUpperCase() + '] Enquiry: ' + enquiry_type;

  const text = [
    'New enquiry from genericdrug.world',
    '',
    'Type: ' + enquiry_type,
    'Name: ' + name,
    'Email: ' + email,
    'Organisation: ' + (organisation || '-'),
    'Language: ' + lang,
    'Submitted (UTC): ' + new Date(now).toISOString(),
    '',
    'Message:',
    message,
    '',
    '---',
    'Reply directly to this email to answer the sender.'
  ].join('\n');

  const html = [
    '<h2>New enquiry from genericdrug.world</h2>',
    '<p><strong>Type:</strong> ' + esc(enquiry_type) + '</p>',
    '<p><strong>Name:</strong> ' + esc(name) + '</p>',
    '<p><strong>Email:</strong> ' + esc(email) + '</p>',
    '<p><strong>Organisation:</strong> ' + esc(organisation || '-') + '</p>',
    '<p><strong>Language:</strong> ' + esc(lang) + '</p>',
    '<p><strong>Submitted (UTC):</strong> ' + esc(new Date(now).toISOString()) + '</p>',
    '<p><strong>Message:</strong></p><p>' + esc(message).replace(/\n/g, '<br>') + '</p>',
    '<hr><p>Reply directly to this email to answer the sender.</p>'
  ].join('');

  try {
    const res = await fetch('https://api.resend.com/emails', {
      method: 'POST',
      headers: {
        'Authorization': 'Bearer ' + key,
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        from,
        to: [to],
        reply_to: email,
        subject,
        text,
        html
      })
    });
    if (!res.ok) {
      const detail = await res.text().catch(() => '');
      return json({ ok: false, error: 'send_failed', status: res.status, detail: detail.slice(0, 200) }, 502);
    }
    return json({ ok: true });
  } catch (e) {
    return json({ ok: false, error: 'send_exception' }, 502);
  }
}
