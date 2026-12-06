// سرویس لینک اشتراکی «دنگی»
//
// یک دنگ را ذخیره می‌کند و یک لینک کوتاه برمی‌گرداند. هر کسی لینک را باز کند
// می‌تواند وضعیت پرداخت همه را ببیند، اسم خودش را تیک بزند و شماره پیگیری
// بانکی‌اش را بگذارد. ذخیره‌سازی در D1 (SQLite) است و کل دنگ در یک ستون JSON.

const TOKEN_ALPHABET = 'abcdefghijkmnpqrstuvwxyz23456789';

let schemaReady = false;

async function ensureSchema(env) {
  if (schemaReady) return;
  await env.DB.prepare(
    'CREATE TABLE IF NOT EXISTS bills (token TEXT PRIMARY KEY, data TEXT NOT NULL, updated_at INTEGER NOT NULL)',
  ).run();
  schemaReady = true;
}

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'no-store',
    },
  });
}

function newToken() {
  const bytes = crypto.getRandomValues(new Uint8Array(12));
  let out = '';
  for (const byte of bytes) out += TOKEN_ALPHABET[byte % TOKEN_ALPHABET.length];
  return out;
}

function clean(value, max) {
  return typeof value === 'string' ? value.trim().slice(0, max) : '';
}

function cleanInt(value) {
  return Number.isFinite(value) ? Math.max(0, Math.trunc(value)) : 0;
}

/** فقط فیلدهای لازم برای ساختن دنگ را قبول می‌کند */
function sanitizeBill(input) {
  const rawParticipants = Array.isArray(input?.participants)
    ? input.participants.slice(0, 10)
    : [];
  if (rawParticipants.length < 2) return null;

  const participants = [];
  for (const raw of rawParticipants) {
    const id = clean(raw?.id, 60);
    const name = clean(raw?.name, 40);
    if (!id || !name) return null;
    participants.push({
      id,
      name,
      share: cleanInt(raw?.share),
      paid: raw?.paid === true,
      tracking: clean(raw?.tracking, 32) || null,
      paidAt: null,
      updatedAt: null,
    });
  }

  return {
    title: clean(input?.title, 40) || 'دنگ',
    total: cleanInt(input?.total),
    date: clean(input?.date, 40),
    dateLabel: clean(input?.dateLabel, 40),
    participants,
    updatedAt: null,
  };
}

async function readBill(env, token) {
  const row = await env.DB.prepare('SELECT data FROM bills WHERE token = ?1')
    .bind(token)
    .first();
  if (!row) return null;
  try {
    return JSON.parse(row.data);
  } catch {
    return null;
  }
}

async function writeBill(env, token, bill) {
  const now = Date.now();
  bill.updatedAt = now;
  await env.DB.prepare(
    'UPDATE bills SET data = ?1, updated_at = ?2 WHERE token = ?3',
  )
    .bind(JSON.stringify(bill), now, token)
    .run();
  return now;
}

async function handleCreate(request, env) {
  let body;
  try {
    body = await request.json();
  } catch {
    return json({ error: 'bad_json' }, 400);
  }

  const bill = sanitizeBill(body);
  if (!bill) return json({ error: 'bad_bill' }, 400);

  await ensureSchema(env);
  const token = newToken();
  const now = Date.now();
  bill.updatedAt = now;

  await env.DB.prepare(
    'INSERT INTO bills (token, data, updated_at) VALUES (?1, ?2, ?3)',
  )
    .bind(token, JSON.stringify(bill), now)
    .run();

  return json({ token, bill });
}

async function handleGet(env, token) {
  await ensureSchema(env);
  const bill = await readBill(env, token);
  if (!bill) return json({ error: 'not_found' }, 404);
  return json({ bill });
}

async function handlePatch(request, env, token) {
  let body;
  try {
    body = await request.json();
  } catch {
    return json({ error: 'bad_json' }, 400);
  }

  await ensureSchema(env);
  const bill = await readBill(env, token);
  if (!bill) return json({ error: 'not_found' }, 404);

  const participantId = clean(body?.participantId, 60);
  const participant = bill.participants.find((p) => p.id === participantId);
  if (!participant) return json({ error: 'unknown_participant' }, 404);

  if (typeof body?.paid === 'boolean') {
    participant.paid = body.paid;
    participant.paidAt = body.paid ? Date.now() : null;
  }
  if (typeof body?.tracking === 'string' || body?.tracking === null) {
    participant.tracking = clean(body.tracking ?? '', 32) || null;
  }
  participant.updatedAt = Date.now();

  const updatedAt = await writeBill(env, token, bill);
  return json({ participants: bill.participants, updatedAt });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const parts = url.pathname.split('/').filter(Boolean);

    try {
      // صفحه‌ی وضعیت دنگ: /b/<token>
      if (request.method === 'GET' && parts[0] === 'b' && parts[1]) {
        if (parts.length === 2) {
          return new Response(page(parts[1]), {
            headers: {
              'content-type': 'text/html; charset=utf-8',
              'cache-control': 'no-store',
            },
          });
        }
      }

      // ساخت دنگ: POST /api/bills
      if (request.method === 'POST' && parts[0] === 'api' && parts[1] === 'bills') {
        if (parts.length === 2) return handleCreate(request, env);
      }

      // خواندن دنگ: GET /api/bills/<token>
      if (request.method === 'GET' && parts[0] === 'api' && parts[1] === 'bills') {
        if (parts.length === 3) return handleGet(env, parts[2]);
      }

      // تغییر وضعیت یک نفر: PATCH /api/bills/<token>
      if (
        request.method === 'PATCH' &&
        parts[0] === 'api' &&
        parts[1] === 'bills' &&
        parts.length === 3
      ) {
        return handlePatch(request, env, parts[2]);
      }

      if (parts.length === 0) {
        return new Response('Dongi bill service', {
          headers: { 'content-type': 'text/plain; charset=utf-8' },
        });
      }

      return json({ error: 'not_found' }, 404);
    } catch (error) {
      return json({ error: 'server_error', detail: String(error?.message ?? error) }, 500);
    }
  },
};

/** صفحه‌ی فارسی وضعیت دنگ */
function page(token) {
  return `<!doctype html>
<html lang="fa" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>دنگی — وضعیت دنگ</title>
<style>
  :root { color-scheme: light; }
  * { box-sizing: border-box; }
  body {
    margin: 0; min-height: 100vh;
    background: #f5f3ff;
    color: #1c1830;
    font-family: system-ui, "Segoe UI", Tahoma, sans-serif;
    display: flex; justify-content: center;
    padding: 18px 14px 40px;
  }
  .wrap { width: 100%; max-width: 520px; }
  .card {
    background: #fff; border-radius: 22px; padding: 20px 18px;
    box-shadow: 0 10px 30px rgba(44, 1, 98, .08);
  }
  .head { display: flex; align-items: flex-start; justify-content: space-between; gap: 12px; }
  h1 { font-size: 20px; margin: 0 0 4px; font-weight: 800; }
  .muted { color: #6b6685; font-size: 12.5px; }
  .badge {
    background: #efeaff; color: #4a2fbf; font-weight: 700; font-size: 13px;
    padding: 7px 11px; border-radius: 12px; white-space: nowrap;
  }
  .stats { display: flex; gap: 26px; margin: 18px 0 10px; }
  .stats div { display: flex; flex-direction: column; gap: 4px; }
  .stats strong { font-size: 15px; }
  .bar { height: 8px; background: #eee9fb; border-radius: 99px; overflow: hidden; }
  .bar > div { height: 100%; width: 0; background: #6c4df6; border-radius: 99px; transition: width .25s ease; }
  .list { list-style: none; margin: 18px 0 0; padding: 0; }
  .row {
    display: flex; flex-wrap: wrap; align-items: center; gap: 10px;
    padding: 12px 2px; border-top: 1px solid #efeaf9;
  }
  .row.is-paid .name { color: #4a2fbf; }
  .check { display: flex; align-items: center; gap: 10px; flex: 1 1 auto; min-width: 0; cursor: pointer; }
  .check input { width: 22px; height: 22px; accent-color: #6c4df6; }
  .name { font-size: 15px; font-weight: 600; overflow-wrap: anywhere; }
  .amount { font-size: 13px; color: #4b4568; white-space: nowrap; }
  .track { flex: 1 1 100%; padding-inline-start: 32px; }
  .track input {
    width: 100%; padding: 10px 12px; border-radius: 12px;
    border: 1px solid #e3dcf7; background: #faf8ff; font-size: 13px;
    font-variant-numeric: tabular-nums;
  }
  .track input:focus { outline: 2px solid #b9a8ff; border-color: transparent; }
  .foot { display: flex; align-items: center; justify-content: space-between; gap: 12px; margin-top: 18px; }
  .btn {
    border: 0; background: #6c4df6; color: #fff; font-weight: 700; font-size: 13.5px;
    padding: 11px 18px; border-radius: 14px; cursor: pointer; font-family: inherit;
  }
  .btn.ghost { background: #efeaff; color: #4a2fbf; }
  .note { color: #6b6685; font-size: 11.5px; line-height: 1.9; text-align: center; margin: 16px 4px 0; }
  .done { text-align: center; color: #1f8a4c; font-weight: 700; font-size: 13px; margin-top: 12px; }
</style>
</head>
<body>
<main class="wrap">
  <section class="card">
    <div class="head">
      <div>
        <h1 id="title">در حال بارگذاری…</h1>
        <p class="muted" id="date"></p>
      </div>
      <span class="badge" id="total"></span>
    </div>

    <div class="stats">
      <div><span class="muted">سهم هر نفر</span><strong id="share">—</strong></div>
      <div><span class="muted">پرداخت‌شده</span><strong id="paid">—</strong></div>
    </div>

    <div class="bar"><div id="bar"></div></div>
    <ul class="list" id="list"></ul>
    <div class="done" id="done" hidden>همه حساب کردن 🎉</div>

    <div class="foot">
      <button class="btn ghost" id="refresh" type="button">بروزرسانی</button>
      <span class="muted" id="status"></span>
    </div>
  </section>
  <p class="note">
    این صفحه مخصوص اعضای همین دنگ است. اسم خودت را تیک بزن و اگر پرداخت کردی
    شماره پیگیری را کنارش بگذار. لینک را جای عمومی منتشر نکن.
  </p>
</main>

<script>
const TOKEN = ${JSON.stringify(token)};
let bill = null;

const $ = (id) => document.getElementById(id);

function money(value) {
  return Number(value || 0).toLocaleString('fa-IR');
}

function moneyT(value) {
  return money(value) + ' تومان';
}

function status(text) {
  $('status').textContent = text;
}

function makeRow(participant) {
  const li = document.createElement('li');
  li.className = 'row' + (participant.paid ? ' is-paid' : '');

  const label = document.createElement('label');
  label.className = 'check';

  const checkbox = document.createElement('input');
  checkbox.type = 'checkbox';
  checkbox.checked = participant.paid === true;
  checkbox.addEventListener('change', function () {
    patch(participant.id, { paid: checkbox.checked });
  });

  const name = document.createElement('span');
  name.className = 'name';
  name.textContent = participant.name;

  label.appendChild(checkbox);
  label.appendChild(name);

  const amount = document.createElement('span');
  amount.className = 'amount';
  amount.textContent = moneyT(participant.share);

  li.appendChild(label);
  li.appendChild(amount);

  if (participant.paid) {
    const wrap = document.createElement('div');
    wrap.className = 'track';

    const input = document.createElement('input');
    input.type = 'tel';
    input.inputMode = 'numeric';
    input.maxLength = 32;
    input.placeholder = 'شماره پیگیری (اختیاری)';
    input.value = participant.tracking || '';
    input.addEventListener('change', function () {
      patch(participant.id, { tracking: input.value.trim() });
    });

    wrap.appendChild(input);
    li.appendChild(wrap);
  }

  return li;
}

function render() {
  if (!bill) return;

  $('title').textContent = bill.title;
  $('date').textContent = bill.dateLabel || '';
  $('total').textContent = moneyT(bill.total);

  const shares = bill.participants.map((p) => p.share);
  const min = Math.min.apply(null, shares);
  const max = Math.max.apply(null, shares);
  $('share').textContent = min === max ? moneyT(min) : money(min) + ' تا ' + moneyT(max);

  const paidCount = bill.participants.filter((p) => p.paid).length;
  $('paid').textContent = money(paidCount) + ' از ' + money(bill.participants.length);
  $('bar').style.width =
    bill.participants.length === 0
      ? '0%'
      : Math.round((paidCount / bill.participants.length) * 100) + '%';
  $('done').hidden = paidCount !== bill.participants.length || bill.participants.length === 0;

  const list = $('list');
  list.textContent = '';
  for (const participant of bill.participants) {
    list.appendChild(makeRow(participant));
  }
}

async function load() {
  status('در حال بروزرسانی…');
  try {
    const response = await fetch('/api/bills/' + TOKEN, { cache: 'no-store' });
    if (!response.ok) throw new Error('bad response');
    const data = await response.json();
    bill = data.bill;
    render();
    status('آخرین وضعیت');
  } catch (error) {
    status('بارگذاری نشد؛ اتصال را چک کن');
  }
}

async function patch(participantId, body) {
  status('در حال ذخیره…');
  try {
    const response = await fetch('/api/bills/' + TOKEN, {
      method: 'PATCH',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify(Object.assign({ participantId: participantId }, body)),
    });
    if (!response.ok) throw new Error('bad response');
    const data = await response.json();
    bill.participants = data.participants;
    render();
    status('ذخیره شد ✓');
  } catch (error) {
    status('ذخیره نشد؛ دوباره امتحان کن');
  }
}

$('refresh').addEventListener('click', load);
load();
</script>
</body>
</html>`;
}
