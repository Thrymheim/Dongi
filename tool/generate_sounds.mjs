// تولید فایل‌های صوتی دنگی (بدون نیاز به فایل صوتی آماده)
// اجرا: node tool/generate_sounds.mjs
import fs from 'node:fs';
import path from 'node:path';

const SR = 22050;
const OUT = path.join(process.cwd(), 'assets', 'sounds');

function writeWav(file, samples) {
  const n = samples.length;
  const buf = Buffer.alloc(44 + n * 2);
  buf.write('RIFF', 0);
  buf.writeUInt32LE(36 + n * 2, 4);
  buf.write('WAVE', 8);
  buf.write('fmt ', 12);
  buf.writeUInt32LE(16, 16);
  buf.writeUInt16LE(1, 20); // PCM
  buf.writeUInt16LE(1, 22); // mono
  buf.writeUInt32LE(SR, 24);
  buf.writeUInt32LE(SR * 2, 28);
  buf.writeUInt16LE(2, 32);
  buf.writeUInt16LE(16, 34);
  buf.write('data', 36);
  buf.writeUInt32LE(n * 2, 40);
  for (let i = 0; i < n; i++) {
    const s = Math.max(-1, Math.min(1, samples[i]));
    buf.writeInt16LE(Math.round(s * 30000), 44 + i * 2);
  }
  fs.writeFileSync(file, buf);
  console.log(`${file}  ${(buf.length / 1024).toFixed(1)} KB`);
}

const len = (sec) => Math.round(sec * SR);
const env = (t, dur, attack = 0.01) => {
  const a = Math.min(1, t / attack);
  const d = Math.pow(1 - t / dur, 2);
  return a * d;
};

// صدای تیک چرخ
function tick() {
  const dur = 0.06;
  const n = len(dur);
  const out = new Float32Array(n);
  for (let i = 0; i < n; i++) {
    const t = i / SR;
    const e = Math.exp(-t * 70);
    out[i] = 0.45 * e * Math.sin(2 * Math.PI * 1500 * t);
  }
  return out;
}

// صدای شروع چرخش
function start() {
  const dur = 0.5;
  const n = len(dur);
  const out = new Float32Array(n);
  let phase = 0;
  for (let i = 0; i < n; i++) {
    const t = i / SR;
    const f = 180 + 700 * (t / dur);
    phase += (2 * Math.PI * f) / SR;
    out[i] = 0.32 * env(t, dur, 0.03) * Math.sin(phase);
  }
  return out;
}

// صدای توقف دراماتیک چرخ
function stop() {
  const dur = 0.75;
  const n = len(dur);
  const out = new Float32Array(n);
  let phase = 0;
  for (let i = 0; i < n; i++) {
    const t = i / SR;
    const f = 110 * Math.pow(0.55, t / 0.4);
    phase += (2 * Math.PI * f) / SR;
    const body = Math.sin(phase) + 0.4 * Math.sin(2 * phase);
    const noise = (Math.random() * 2 - 1) * Math.exp(-t * 45) * 0.35;
    out[i] = 0.7 * env(t, dur, 0.005) * body + noise;
  }
  return out;
}

// صدای شادی اعلام بازنده
function win() {
  const notes = [523.25, 659.25, 783.99, 1046.5];
  const per = 0.18;
  const n = len(per * notes.length);
  const out = new Float32Array(n);
  notes.forEach((freq, idx) => {
    const offset = Math.floor(idx * per * 0.75 * SR);
    const noteLen = len(per * 1.4);
    for (let i = 0; i < noteLen; i++) {
      const t = i / SR;
      const e = Math.exp(-t * 5.5);
      const s = 0.26 * e * Math.sin(2 * Math.PI * freq * t);
      const pos = offset + i;
      if (pos < n) out[pos] += s;
    }
  });
  return out;
}

// صدای نجات یافتن (حالت حذفی)
function safe() {
  const notes = [783.99, 1046.5];
  const per = 0.11;
  const n = len(per * notes.length) + len(0.08);
  const out = new Float32Array(n);
  notes.forEach((freq, idx) => {
    const offset = Math.floor(idx * per * SR);
    const noteLen = len(0.2);
    for (let i = 0; i < noteLen; i++) {
      const t = i / SR;
      const e = Math.exp(-t * 16);
      const pos = offset + i;
      if (pos < n) out[pos] += 0.3 * e * Math.sin(2 * Math.PI * freq * t);
    }
  });
  return out;
}

fs.mkdirSync(OUT, { recursive: true });
writeWav(path.join(OUT, 'tick.wav'), tick());
writeWav(path.join(OUT, 'start.wav'), start());
writeWav(path.join(OUT, 'stop.wav'), stop());
writeWav(path.join(OUT, 'win.wav'), win());
writeWav(path.join(OUT, 'safe.wav'), safe());
