(function () {
  var input = document.getElementById('drug-search');
  if (!input) return;

  var cards = Array.prototype.slice.call(document.querySelectorAll('[data-drug-card]'));
  var chips = Array.prototype.slice.call(document.querySelectorAll('[data-category-chip]'));
  var formFilter = document.getElementById('form-filter');
  var count = document.getElementById('result-count');
  var empty = document.getElementById('empty-state');
  var resultSuffix = count ? (count.textContent || '').replace(/^\s*\d+\s*/, '') : 'medicine profiles';
  var state = { q: '', category: '', form: '' };

  function normalise(value) {
    return (value || '').toLowerCase().trim();
  }

  function apply() {
    var shown = 0;
    cards.forEach(function (card) {
      var haystack = normalise(card.getAttribute('data-search'));
      var matchText = !state.q || haystack.indexOf(state.q) !== -1;
      var matchCategory = !state.category || card.getAttribute('data-category') === state.category;
      var matchForm = !state.form || card.getAttribute('data-form') === state.form;
      var visible = matchText && matchCategory && matchForm;
      card.hidden = !visible;
      if (visible) shown += 1;
    });
    if (count) count.textContent = (resultSuffix ? shown + ' ' + resultSuffix : String(shown));
    if (empty) empty.hidden = shown !== 0;
  }

  input.addEventListener('input', function () {
    state.q = normalise(input.value);
    apply();
  });

  chips.forEach(function (chip) {
    chip.addEventListener('click', function () {
      state.category = chip.getAttribute('data-category-chip') || '';
      chips.forEach(function (other) {
        other.setAttribute('aria-pressed', other === chip ? 'true' : 'false');
      });
      apply();
    });
  });

  if (formFilter) {
    formFilter.addEventListener('change', function () {
      state.form = formFilter.value;
      apply();
    });
  }
})();

(function () {
  var input = document.getElementById('news-search');
  if (!input) return;

  var cards = Array.prototype.slice.call(document.querySelectorAll('[data-news-card]'));
  var chips = Array.prototype.slice.call(document.querySelectorAll('[data-news-chip]'));
  var count = document.getElementById('news-count-num');
  var empty = document.getElementById('news-empty');
  var state = { q: '', category: '' };

  function normalise(value) {
    return (value || '').toLowerCase().trim();
  }

  function apply() {
    var shown = 0;
    cards.forEach(function (card) {
      var haystack = normalise(card.getAttribute('data-news-search'));
      var matchText = !state.q || haystack.indexOf(state.q) !== -1;
      var matchCategory = !state.category || card.getAttribute('data-news-category') === state.category;
      var visible = matchText && matchCategory;
      card.hidden = !visible;
      if (visible) shown += 1;
    });
    if (count) count.textContent = shown;
    if (empty) empty.hidden = shown !== 0;
  }

  input.addEventListener('input', function () {
    state.q = normalise(input.value);
    apply();
  });

  chips.forEach(function (chip) {
    chip.addEventListener('click', function () {
      state.category = chip.getAttribute('data-news-chip') || '';
      chips.forEach(function (other) {
        other.setAttribute('aria-pressed', other === chip ? 'true' : 'false');
      });
      apply();
    });
  });
})();
