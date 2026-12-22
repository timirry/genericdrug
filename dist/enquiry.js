(function () {
  var forms = document.querySelectorAll('form.enquiry-form');
  if (!forms.length) return;

  var MSG = {
    en: { sending: 'Sending…', ok: 'Thank you. Your enquiry was sent.', fail: 'Sorry, sending failed. Please try again or use the email address on this page.' },
    es: { sending: 'Enviando…', ok: 'Gracias. Su consulta ha sido enviada.', fail: 'Lo sentimos, no se pudo enviar. Inténtelo de nuevo o use el correo de esta página.' },
    fr: { sending: 'Envoi…', ok: 'Merci. Votre demande a été envoyée.', fail: 'Désolé, l’envoi a échoué. Réessayez ou utilisez l’adresse e-mail de cette page.' },
    zh: { sending: '正在发送…', ok: '谢谢，您的咨询已发送。', fail: '抱歉，发送失败。请重试或使用本页的邮箱地址。' },
    de: { sending: 'Wird gesendet…', ok: 'Vielen Dank. Ihre Anfrage wurde gesendet.', fail: 'Leider fehlgeschlagen. Bitte versuchen Sie es erneut oder nutzen Sie die E-Mail-Adresse auf dieser Seite.' },
    pt: { sending: 'A enviar…', ok: 'Obrigado. O seu pedido foi enviado.', fail: 'Desculpe, falhou o envio. Tente novamente ou use o e-mail nesta página.' },
    it: { sending: 'Invio…', ok: 'Grazie. La sua richiesta è stata inviata.', fail: 'Spiacenti, invio non riuscito. Riprovi o usi l’e-mail in questa pagina.' },
    ja: { sending: '送信中…', ok: 'ありがとうございます。お問い合わせを送信しました。', fail: '申し訳ありません。送信に失敗しました。再試行するか、このページのメールアドレスをご利用ください。' },
    ar: { sending: 'جارٍ الإرسال…', ok: 'شكرًا. تم إرسال استفسارك.', fail: 'عذرًا، فشل الإرسال. حاول مرة أخرى أو استخدم البريد الإلكتروني في هذه الصفحة.' },
    ru: { sending: 'Отправка…', ok: 'Спасибо. Ваш запрос отправлен.', fail: 'Извините, отправка не удалась. Повторите или используйте адрес на этой странице.' }
  };

  function setStatus(form, text, isError) {
    var status = form.querySelector('.enquiry-status');
    if (!status) return;
    status.textContent = text;
    status.className = 'enquiry-status' + (isError ? ' is-error' : ' is-ok');
  }

  Array.prototype.forEach.call(forms, function (form) {
    form.addEventListener('submit', function (e) {
      e.preventDefault();
      var lang = form.getAttribute('data-lang') || 'en';
      var msg = MSG[lang] || MSG.en;
      var btn = form.querySelector('button[type="submit"]');
      var payload = {};
      Array.prototype.forEach.call(form.elements, function (el) {
        if (el.name) payload[el.name] = el.value;
      });
      payload.lang = lang;
      if (payload._honey) return;

      if (btn) { btn.disabled = true; }
      setStatus(form, msg.sending, false);

      fetch('/api/contact', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload)
      }).then(function (res) {
        return res.json().catch(function () { return { ok: false }; });
      }).then(function (data) {
        if (data && data.ok) {
          if (window.dataLayer) window.dataLayer.push({ event: 'enquiry_submit', lang: lang, type: payload.enquiry_type });
          window.location.href = form.getAttribute('data-next') || '/thanks/';
        } else {
          setStatus(form, msg.fail, true);
          if (btn) { btn.disabled = false; }
        }
      }).catch(function () {
        setStatus(form, msg.fail, true);
        if (btn) { btn.disabled = false; }
      });
    });
  });
})();
