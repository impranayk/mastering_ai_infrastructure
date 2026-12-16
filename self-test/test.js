'use strict';
/* Self-test for "Mastering AI Infrastructure". TESTS comes from questions.js (built by build.py from bank/*.py).
   TESTS = [{part, title, units: [{id, label, title, q: [{s, q, f, o: [[text, why], ...]}]}]}]
   The first option of every question is the right one; options and questions are shuffled on every attempt.
   Best scores stay in this browser (localStorage); nothing is sent anywhere. */
(() => {
  const $ = (q) => document.querySelector(q);
  const esc = (t) => String(t).replace(/[&<>"]/g, (c) => ({'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;'}[c]));
  const KEY = 'mai-selftest-v2';
  const MIX = 20;                                      // questions in a whole-Part test
  const store = {
    get() { try { return JSON.parse(localStorage.getItem(KEY)) || {}; } catch (e) { return {}; } },
    set(v) { try { localStorage.setItem(KEY, JSON.stringify(v)); } catch (e) { /* private mode */ } },
  };
  const shuffle = (a) => { a = a.slice(); for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; } return a; };
  const where = (s) => (s.startsWith('Lab') ? s : 'Section ' + s);
  const rich = (t) => esc(t).replace(/`([^`]+)`/g, '<code>$1</code>');

  // every test, by id: one per chapter (or lab group), plus a mixed test per Part
  const ALL = {};
  for (const p of TESTS) {
    for (const u of p.units) ALL[u.id] = {...u, part: p.part, partTitle: p.title};
    ALL['part-' + p.part] = {id: 'part-' + p.part, label: 'Part ' + p.part, title: 'Mixed test: ' + p.title, part: p.part,
      partTitle: p.title, mixed: true, q: p.units.flatMap((u) => u.q)};
  }
  const IDS = Object.keys(ALL);

  let test = null, order = [], pos = 0, answered = null, missed = [], right = 0;

  function show(id) {
    for (const v of ['home', 'quiz', 'result']) $('#' + v).hidden = v !== id;
    window.scrollTo(0, 0);
  }

  function card(t, best) {
    const b = best[t.id], n = t.mixed ? Math.min(MIX, t.q.length) : t.q.length;
    const pct = b ? Math.round(100 * b.score / b.of) : null;
    return `<button class="unit${t.mixed ? ' mixed' : ''}" data-test="${t.id}">
      <span class="u-n">${esc(t.mixed ? 'Whole Part ' + t.part : t.label)}</span>
      <span class="u-t">${esc(t.mixed ? `${n} questions drawn from every chapter of Part ${t.part}` : t.title)}</span>
      <span class="u-f"><span class="best${pct >= 80 ? ' good' : ''}">${b ? `Best: ${b.score} of ${b.of}` : `${n} questions`}</span>
        <span class="arrow" aria-hidden="true">→</span></span>
    </button>`;
  }

  function home() {
    test = null;
    const best = store.get();
    const total = TESTS.reduce((a, p) => a + p.units.reduce((b, u) => b + u.q.length, 0), 0);
    $('#total').textContent = total.toLocaleString('en-US');
    $('#parts').innerHTML = TESTS.map((p) => `<section class="part-block">
        <h2><span>Part ${p.part}</span> ${esc(p.title)}</h2>
        <div class="units">${p.units.map((u) => card(ALL[u.id], best)).join('')}${card(ALL['part-' + p.part], best)}</div>
      </section>`).join('');
    show('home');
  }

  function start(id) {
    test = ALL[id];
    if (!test) return home();
    let qs = shuffle(test.q);
    if (test.mixed) qs = qs.slice(0, MIX);
    order = qs.map((q) => ({...q, opts: shuffle(q.o.map(([text, why], i) => ({text, why, ok: i === 0})))}));
    pos = 0; right = 0; missed = [];
    $('#q-part').textContent = `Part ${test.part} · ${test.label}`;
    $('#q-title').textContent = test.title;
    show('quiz');
    render();
  }

  function render() {
    const q = order[pos];
    answered = null;
    $('#q-count').textContent = `Question ${pos + 1} of ${order.length}`;
    $('#bar').style.width = (100 * pos / order.length) + '%';
    $('#q-card').innerHTML = `<p class="q-text">${rich(q.q)}</p>
      <div class="opts">${q.opts.map((o, i) => `<button class="opt" data-opt="${i}"><span class="key">${i + 1}</span><span>${rich(o.text)}</span></button>`).join('')}</div>
      <div id="after"></div>`;
  }

  function choose(i) {
    if (answered !== null || !test) return;
    const q = order[pos];
    answered = i;
    const pick = q.opts[i], good = pick.ok, ok = q.opts.find((o) => o.ok);
    if (good) right++; else missed.push(q);
    document.querySelectorAll('.opt').forEach((b, k) => {
      b.disabled = true;
      b.classList.add(q.opts[k].ok ? 'right' : k === i ? 'wrong' : 'dim');
    });
    const others = q.opts.filter((o) => !o.ok && o !== pick);
    const last = pos === order.length - 1;
    $('#after').innerHTML = `<div class="explain">
        <div class="verdict ${good ? 'yes' : 'no'}">${good ? 'Right' : 'Not quite'}</div>
        ${good ? `<div class="ex ans"><div class="lbl">The right answer</div><p><b>${rich(ok.text)}.</b> ${rich(ok.why)}</p></div>`
               : `<div class="ex"><div class="lbl">Your answer</div><p><b>${rich(pick.text)}.</b> ${rich(pick.why)}</p></div>
                  <div class="ex ans"><div class="lbl">The right answer</div><p><b>${rich(ok.text)}.</b> ${rich(ok.why)}</p></div>`}
        ${q.f ? `<div class="formula"><span>Formula</span><code>${esc(q.f)}</code></div>` : ''}
        <div class="ex-others"><div class="lbl">${good ? 'The other options' : 'The remaining options'}</div>
          <ul>${others.map((o) => `<li><span>${rich(o.text)}</span> ${rich(o.why)}</li>`).join('')}</ul></div>
        <div class="reread">Read more in the book: <b>${esc(where(q.s))}</b></div>
      </div>
      <div class="next-row"><span class="hint">Press Enter to continue</span>
        <button class="primary" id="next">${last ? 'See your score' : 'Next question'}</button></div>`;
    $('#bar').style.width = (100 * (pos + 1) / order.length) + '%';
    $('#next').focus({preventScroll: true});
  }

  function next() {
    if (answered === null) return;
    if (pos < order.length - 1) { pos++; render(); window.scrollTo(0, $('#quiz').offsetTop - 70); } else finish();
  }

  function finish() {
    const of = order.length, pct = Math.round(100 * right / of);
    const best = store.get();
    if (!best[test.id] || right > best[test.id].score) { best[test.id] = {score: right, of}; store.set(best); }
    const msg = pct >= 80 ? 'You know this well. Move on to the next one.'
      : pct >= 50 ? 'A good base. Reread the sections below, then try again.'
        : 'Reread this chapter before going on; the sections below are the place to start.';
    const nextId = test.mixed ? null : IDS[IDS.indexOf(test.id) + 1];
    const nxt = nextId ? ALL[nextId] : null;
    const secs = [...new Set(missed.map((q) => q.s))].sort((a, b) => a.localeCompare(b, 'en', {numeric: true}));
    $('#result').innerHTML = `<div class="score">
        <div class="q-part">Part ${test.part} · ${esc(test.label)}</div>
        <h1>${right} of ${of} correct (${pct}%)</h1>
        <p>${msg}</p>
        <div class="actions">
          <button class="primary" data-test="${test.id}">Try again</button>
          ${nxt ? `<button class="ghost" data-test="${nxt.id}">Next: ${esc(nxt.mixed ? 'Whole Part ' + nxt.part : nxt.label)}</button>` : ''}
          <button class="ghost" data-home>All tests</button>
        </div>
      </div>
      ${missed.length ? `<div class="missed"><h2>Worth another look: ${secs.map(where).join(', ')}</h2>
        ${missed.map((q) => { const ok = q.opts.find((o) => o.ok); return `<div class="miss"><div class="miss-q">${rich(q.q)}</div>
          <div class="miss-a"><b>Answer:</b> ${rich(ok.text)}. ${rich(ok.why)}</div>${q.f ? `<div class="formula small"><code>${esc(q.f)}</code></div>` : ''}
          <div class="miss-s">Read more: ${esc(where(q.s))}</div></div>`; }).join('')}</div>`
        : '<p class="all-right">Every answer right.</p>'}`;
    show('result');
  }

  function go(id) {
    if (location.hash !== '#' + id) { try { history.pushState(null, '', '#' + id); } catch (e) { /* file:// */ } }
    start(id);
  }
  function goHome() {
    if (location.hash) { try { history.pushState(null, '', location.pathname); } catch (e) { /* file:// */ } }
    home();
  }

  document.addEventListener('click', (e) => {
    const b = e.target.closest('button'); if (!b) return;
    if (b.dataset.home !== undefined) goHome();
    else if (b.dataset.test) go(b.dataset.test);
    else if (b.dataset.opt !== undefined) choose(+b.dataset.opt);
    else if (b.id === 'next') next();
  });
  document.addEventListener('keydown', (e) => {
    if ($('#quiz').hidden || e.ctrlKey || e.metaKey || e.altKey) return;
    if (/^[1-4]$/.test(e.key) && answered === null) choose(+e.key - 1);
    else if (e.key === 'Enter' && answered !== null && document.activeElement?.id !== 'next') { e.preventDefault(); next(); }
  });

  function route() {
    const id = location.hash.slice(1);
    if (ALL[id]) { if (!test || test.id !== id || $('#quiz').hidden) start(id); }
    else home();
  }
  window.addEventListener('hashchange', route);
  window.addEventListener('popstate', route);
  route();
})();
