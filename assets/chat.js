(function () {
  var cfg = window.CHAT_CONFIG;
  if (!cfg || !cfg.strings) return;
  var s = cfg.strings;

  function track(name, extra) {
    if (!window.dataLayer) return;
    var payload = { event: name, lang: cfg.lang || 'en' };
    if (extra) {
      for (var k in extra) {
        if (Object.prototype.hasOwnProperty.call(extra, k)) payload[k] = extra[k];
      }
    }
    window.dataLayer.push(payload);
  }

  function safeUrl(url) {
    return typeof url === 'string' && (/^\//.test(url) || /^https:\/\//.test(url)) ? url : '';
  }

  var launcher = document.createElement('button');
  launcher.type = 'button';
  launcher.className = 'chat-launcher';
  launcher.textContent = s.chat_button;
  launcher.setAttribute('aria-expanded', 'false');

  var panel = document.createElement('section');
  panel.className = 'chat-panel';
  panel.hidden = true;
  panel.setAttribute('aria-label', s.chat_title);

  var head = document.createElement('div');
  head.className = 'chat-head';
  var title = document.createElement('strong');
  title.textContent = s.chat_title;
  var subtitle = document.createElement('span');
  subtitle.textContent = s.chat_subtitle;
  head.appendChild(title);
  head.appendChild(subtitle);

  var log = document.createElement('div');
  log.className = 'chat-log';
  log.setAttribute('role', 'log');
  log.setAttribute('aria-live', 'polite');
  var welcome = document.createElement('div');
  welcome.className = 'chat-msg assistant';
  welcome.textContent = s.chat_welcome;
  log.appendChild(welcome);

  var form = document.createElement('form');
  form.className = 'chat-form';
  var input = document.createElement('input');
  input.type = 'text';
  input.placeholder = s.chat_placeholder;
  input.setAttribute('aria-label', s.chat_placeholder);
  var send = document.createElement('button');
  send.type = 'submit';
  send.textContent = s.chat_send;
  form.appendChild(input);
  form.appendChild(send);

  var note = document.createElement('div');
  note.className = 'chat-note';
  note.textContent = s.chat_disclaimer;

  panel.appendChild(head);
  panel.appendChild(log);
  panel.appendChild(form);
  panel.appendChild(note);
  document.body.appendChild(launcher);
  document.body.appendChild(panel);

  launcher.addEventListener('click', function () {
    panel.hidden = !panel.hidden;
    launcher.setAttribute('aria-expanded', panel.hidden ? 'false' : 'true');
    if (!panel.hidden) {
      track('chat_open', { state: 'open' });
      input.focus();
    }
  });

  function addMessage(text, who) {
    var msg = document.createElement('div');
    msg.className = 'chat-msg ' + who;
    msg.textContent = text;
    log.appendChild(msg);
    log.scrollTop = log.scrollHeight;
    return msg;
  }

  function appendCitations(parent, citations) {
    if (!citations || !citations.length) return;
    var list = document.createElement('div');
    list.className = 'chat-cites';
    var label = document.createElement('span');
    label.className = 'chat-cites-label';
    label.textContent = s.chat_sources || 'Sources';
    list.appendChild(label);
    var count = 0;
    for (var i = 0; i < citations.length && count < 4; i++) {
      var url = safeUrl(citations[i] && citations[i].url);
      if (!url) continue;
      var a = document.createElement('a');
      a.className = 'chat-cite';
      a.href = url;
      if (/^https:\/\//.test(url)) {
        a.target = '_blank';
        a.rel = 'noopener noreferrer';
      }
      a.textContent = (citations[i].title || url).slice(0, 90);
      list.appendChild(a);
      count++;
    }
    if (count) parent.appendChild(list);
  }

  form.addEventListener('submit', function (event) {
    event.preventDefault();
    var question = input.value.trim();
    if (!question) return;
    addMessage(question, 'user');
    input.value = '';
    send.disabled = true;
    var pending = addMessage('...', 'assistant');
    track('chat_ask', { question_length: question.length });

    fetch('/api/ask', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ question: question, lang: cfg.lang })
    })
      .then(function (response) {
        if (!response.ok) throw new Error('bad response');
        return response.json();
      })
      .then(function (data) {
        var mode = (data && data.mode) || 'llm';
        pending.textContent = (data && data.answer) ? data.answer : s.chat_error;
        appendCitations(pending, data && data.citations);
        if (mode === 'curated') track('chat_faq_hit', { mode: mode });
        if (mode === 'error' || mode === 'rate_limit') track('chat_error', { mode: mode });
        var c = data && data.contact;
        if (c && c.email) {
          var subject = 'Information question - ' + cfg.lang;
          var link = document.createElement('a');
          link.className = 'chat-contact';
          link.href = 'mailto:' + c.email + '?subject=' + encodeURIComponent(subject);
          link.textContent = c.label || c.email;
          pending.appendChild(document.createElement('br'));
          pending.appendChild(link);
        }
        if (mode !== 'curated' && (s.chat_enquiry || cfg.enquiryUrl)) {
          var enquiry = document.createElement('a');
          enquiry.className = 'chat-contact';
          enquiry.href = cfg.enquiryUrl || '/contact/#enquiry';
          enquiry.textContent = s.chat_enquiry || 'Send an enquiry';
          pending.appendChild(document.createElement('br'));
          pending.appendChild(enquiry);
        }
      })
      .catch(function () {
        pending.textContent = s.chat_error;
        track('chat_error', { mode: 'network' });
      })
      .then(function () {
        send.disabled = false;
        log.scrollTop = log.scrollHeight;
      });
  });
})();
