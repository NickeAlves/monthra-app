// The public page's story: a November walks from day 1 to today, then
// four taps show which side moves. The figures of each day come computed in
// #demo (tool/build_landing.dart, checked against the app's own rules);
// here they only add up. No innerHTML and no inline styles: the page's CSP
// has neither, and enforces Trusted Types.
(function () {
  'use strict';
  const $ = (selector) => document.querySelector(selector);
  const demo = JSON.parse($('#demo').textContent);
  const text = demo.text;
  const calm = window.matchMedia('(prefers-reduced-motion: reduce)');
  const lang = document.documentElement.lang;
  const TODAY = demo.today;
  const LAST = demo.days.length;

  // --- Formats: the app's (MoneyFormat): U+2212, the locale's digits.
  const digits = new Intl.NumberFormat(lang, {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
    useGrouping: 'always',
  });
  const sign = (n, always) => {
    if (n < 0) return '\u2212';
    return always && n > 0 ? '+' : '';
  };
  const money = (cents, always) =>
    sign(cents, always) + demo.money.replace('#', digits.format(Math.abs(cents) / 100));
  const percent = (hundredths) =>
    sign(hundredths, true) + demo.percent.replace('#', digits.format(Math.abs(hundredths) / 100));
  const fill = (message, values) => message.replace(/\{(\w+)\}/g, (_, key) => values[key]);

  // --- State.
  const TAPS = {
    expense: { icon: 'utensils', lane: 0, balance: -12000, net: -12000 },
    income: { icon: 'laptop', lane: 0, balance: 90000, net: 90000, gain: true },
    buy: { icon: 'chart-candlestick', lane: 1, value: 41500, base: 41500 },
    pay: { icon: 'banknote', lane: 1, net: 1250, profit: 1250, crosses: true },
  };
  let day = TODAY;
  let added = [];
  let said = '';
  let timer = 0;

  const lane = $('#lane');
  const days = [...lane.querySelectorAll('button')];
  const walker = lane.querySelector('.walker');
  const labels = days.map((b) => (b.dataset.events ? b.dataset.events.split('|') : []));
  const at = (d) => {
    const [balance, net, value, profit] = demo.days[d - 1];
    const now = { balance, net, value, profit, base: demo.base };
    if (d >= TODAY) {
      for (const kind of added) {
        for (const key of Object.keys(now)) now[key] += TAPS[kind][key] || 0;
      }
    }
    return now;
  };

  function icon(name) {
    const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
    svg.setAttribute('class', 'ic');
    svg.setAttribute('aria-hidden', 'true');
    const use = document.createElementNS('http://www.w3.org/2000/svg', 'use');
    use.setAttribute('href', '#i-' + name);
    svg.append(use);
    return svg;
  }

  // Totals count to their value in 400 ms, as in the app.
  const counters = new WeakMap();
  function count(el, to, format) {
    const known = counters.get(el);
    const from = known ? known.value : to;
    if (known) cancelAnimationFrame(known.frame);
    const state = { value: to, frame: 0 };
    counters.set(el, state);
    if (calm.matches || from === to) {
      el.textContent = format(to);
      return;
    }
    const start = performance.now();
    const step = (now) => {
      const t = Math.min(1, (now - start) / 400);
      el.textContent = format(Math.round(from + (to - from) * (1 - (1 - t) ** 3)));
      if (t < 1) state.frame = requestAnimationFrame(step);
    };
    state.frame = requestAnimationFrame(step);
  }

  // --- The two lanes.
  // Today's cell gets what was tapped: three icons fit, then a count.
  function drawToday() {
    const cell = days[TODAY - 1];
    const lanes = [[], []];
    for (const kind of added) {
      const tap = TAPS[kind];
      lanes[tap.lane].push([tap.icon, tap.gain ? 'gain' : '']);
      if (tap.crosses) lanes[0].push([tap.icon, 'gain rise']);
    }
    [cell.firstElementChild, cell.lastElementChild].forEach((box, i) => {
      const all = lanes[i];
      const shown = all.length > 3 ? all.slice(-2) : all;
      const nodes = shown.map(([name, className]) => {
        const mark = document.createElement('i');
        mark.className = className;
        mark.append(icon(name));
        return mark;
      });
      if (all.length > 3) {
        const more = document.createElement('em');
        more.textContent = '+' + (all.length - 2);
        nodes.unshift(more);
      }
      box.replaceChildren(...nodes);
    });
    cell.classList.toggle('cross', added.includes('pay'));
    labels[TODAY - 1] = added.map((kind) => text['ev' + kind]);
    cell.setAttribute(
      'aria-label',
      fill(text.dayToday, { day: TODAY }) + ': ' + (labels[TODAY - 1].join(', ') || text.dayEmpty),
    );
  }

  function story(d) {
    if (!text['story' + d]) return null;
    const { balance, net } = at(d);
    if (d === TODAY && net < 0) return fill(text.story23less, { amount: money(-net) });
    return fill(text['story' + d], { amount: money(d === 1 ? balance : net) });
  }

  function sentence(playing) {
    if (day === TODAY && said) return said;
    const line = story(day);
    if (line) return line;
    if (playing) {
      for (let d = day; d > 0; d--) if (story(d)) return story(d);
    }
    const list = labels[day - 1];
    if (day > TODAY) return list.length ? fill(text.ahead, { event: list[0] }) : text.free;
    return list.length ? list.join(' ' + text.and + ' ') + '.' : text.quiet;
  }

  function balanceLabel() {
    if (day > TODAY) return text.balanceAhead;
    return day === TODAY ? text.balanceToday : fill(text.balanceOn, { day });
  }
  function draw(playing) {
    days.forEach((b, i) => {
      const d = i + 1;
      b.classList.toggle('on', d <= day || day >= TODAY);
      b.classList.toggle('later', d > Math.max(day, TODAY));
      b.setAttribute('aria-pressed', String(d === day));
      b.tabIndex = d === day ? 0 : -1;
    });
    placeWalker();
    const say = $('#say');
    say.setAttribute('aria-live', playing ? 'off' : 'polite');
    const line = sentence(playing);
    if (say.textContent !== line) {
      const talk = document.createElement('span');
      talk.className = 'talk';
      talk.textContent = line;
      say.replaceChildren(talk);
    }
    const now = at(day);
    $('#balance-label').textContent = balanceLabel();
    count($('#balance'), now.balance, (v) => money(v));
    count($('#net'), now.net, (v) => money(v, true));
    $('#net').classList.toggle('up', now.net > 0);
    count($('#value'), now.value, (v) => money(v));
    count($('#rate'), Math.round((now.profit / now.base) * 10000), percent);
    $('#reset').disabled = !added.length;
  }

  function placeWalker() {
    const cell = days[day - 1];
    walker.textContent = day;
    walker.style.transform = `translateX(${cell.offsetLeft + cell.offsetWidth / 2 - 14}px)`;
  }

  function go(d, playing) {
    day = Math.max(1, Math.min(LAST, d));
    draw(playing);
    const cell = days[day - 1];
    lane.scrollTo({
      left: cell.offsetLeft - lane.clientWidth / 2 + cell.offsetWidth / 2,
      behavior: calm.matches ? 'auto' : 'smooth',
    });
    return cell;
  }

  // --- The story: a pause and a sentence on the days that tell it.
  const play = $('#play');
  function label() {
    play.querySelector('use').setAttribute('href', timer ? '#i-pause' : '#i-play');
    const next = day >= TODAY ? text.replay : text.resume;
    play.lastElementChild.textContent = timer ? text.pause : next;
  }
  function stop() {
    clearTimeout(timer);
    timer = 0;
    label();
  }
  function tick() {
    go(day + 1, true);
    if (day >= TODAY) stop();
    else timer = setTimeout(tick, text['story' + day] ? 1750 : 220);
  }
  function start() {
    said = '';
    if (day >= TODAY) go(1, true);
    timer = setTimeout(tick, 1300);
    label();
  }
  play.addEventListener('click', () => (timer ? stop() : start()));

  lane.addEventListener('click', (event) => {
    const cell = event.target.closest('button');
    if (!cell) return;
    stop();
    go(days.indexOf(cell) + 1);
    label();
  });
  lane.addEventListener('keydown', (event) => {
    const to = { ArrowRight: day + 1, ArrowLeft: day - 1, Home: 1, End: LAST }[event.key];
    if (to === undefined) return;
    event.preventDefault();
    stop();
    go(to).focus({ preventScroll: true });
    label();
  });
  window.addEventListener('resize', placeWalker);

  // --- The four taps.
  function hop(el) {
    if (calm.matches) return;
    el.animate([{ transform: 'none' }, { transform: 'translateY(-7px)' }, { transform: 'none' }], {
      duration: 420,
      easing: 'cubic-bezier(.34, 1.56, .64, 1)',
    });
  }
  for (const button of document.querySelectorAll('[data-tap]')) {
    button.addEventListener('click', () => {
      const kind = button.dataset.tap;
      stop();
      added.push(kind);
      said = text['tap' + kind];
      drawToday();
      go(TODAY);
      label();
      if (TAPS[kind].balance) hop($('#balance'));
      if (TAPS[kind].net) hop($('#net'));
      if (TAPS[kind].value) hop($('#value'));
      if (TAPS[kind].profit) hop($('#rate'));
    });
  }
  $('#reset').addEventListener('click', () => {
    stop();
    added = [];
    said = text.reset;
    drawToday();
    go(TODAY);
    label();
    $('[data-tap]').focus();
  });

  // --- The budget scene.
  const LIMIT = 60000;
  const SPENT = 49481;
  const DINNER = 4500;
  let dinners = 0;
  function drawBudget() {
    const used = SPENT + dinners * DINNER;
    const over = used > LIMIT;
    $('#eat-used').textContent = fill(text.of, { used: money(used), limit: money(LIMIT) });
    const bar = $('#eat-bar');
    bar.style.width = Math.min(100, (used / LIMIT) * 100) + '%';
    bar.classList.toggle('over', over);
    const [status, detail] = $('#eat-status').children;
    status.className = over ? 'bad' : 'warn';
    status.textContent = over ? text.over : text.near;
    detail.textContent = fill(over ? text.overText : text.nearText, { amount: money(Math.abs(LIMIT - used)) });
    $('#eat-undo').disabled = dinners === 0;
    $('#eat-more').disabled = dinners > 7;
  }
  $('#eat-more').addEventListener('click', () => { dinners++; drawBudget(); });
  $('#eat-undo').addEventListener('click', () => { dinners--; drawBudget(); });

  // --- The quote scene.
  let quote = demo.fund.quote;
  function drawQuote() {
    const profit = demo.fund.profit + demo.fund.units * (quote - demo.fund.quote);
    count($('#fund'), demo.fund.units * quote, (v) => money(v));
    $('#quote').textContent = money(quote);
    $('#quote-bar').style.width = quote / 60 + '%';
    $('#gain').textContent = fill(text.return, {
      amount: money(profit, true),
      percent: percent(Math.round((profit / demo.base) * 10000)),
    });
    $('[data-quote="-200"]').disabled = quote <= 2550;
    $('[data-quote="200"]').disabled = quote >= 5950;
  }
  for (const button of document.querySelectorAll('[data-quote]')) {
    button.addEventListener('click', () => { quote += Number(button.dataset.quote); drawQuote(); });
  }

  // --- Start: the first day, playing once the timeline is on screen; the
  // last day, still, under reduced motion.
  drawBudget();
  drawQuote();
  if (calm.matches) {
    go(TODAY);
  } else {
    go(1);
    const seen = new IntersectionObserver((entries) => {
      if (!entries.some((e) => e.isIntersecting)) return;
      seen.disconnect();
      if (!timer && day === 1) start();
    }, { threshold: 0.4 });
    seen.observe(lane);
    const enter = new IntersectionObserver((entries) => {
      for (const entry of entries) {
        if (!entry.isIntersecting) continue;
        entry.target.classList.replace('arm', 'go');
        enter.unobserve(entry.target);
      }
    }, { threshold: 0.35 });
    for (const scene of document.querySelectorAll('[data-scene]')) {
      scene.classList.add('arm');
      enter.observe(scene);
    }
  }
  label();
  document.documentElement.classList.remove('waiting');
})();
