(function () {
  var cfg = window.CHAT_CONFIG;
  if (!cfg || !cfg.strings) return;
  var s = cfg.strings;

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
    if (!panel.hidden) input.focus();
  });

  function addMessage(text, who) {
    var msg = document.createElement('div');
    msg.className = 'chat-msg ' + who;
    msg.textContent = text;
    log.appendChild(msg);
    log.scrollTop = log.scrollHeight;
    return msg;
  }

  form.addEventListener('submit', function (event) {
    event.preventDefault();
    var question = input.value.trim();
    if (!question) return;
    addMessage(question, 'user');
    input.value = '';
    send.disabled = true;
    var pending = addMessage('...', 'assistant');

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
        pending.textContent = (data && data.answer) ? data.answer : s.chat_error;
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
      })
      .catch(function () {
        pending.textContent = s.chat_error;
      })
      .then(function () {
        send.disabled = false;
        log.scrollTop = log.scrollHeight;
      });
  });
})();
