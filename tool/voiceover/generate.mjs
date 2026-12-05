// Makes a story's voiceovers with ElevenLabs from a direction sheet
// (e.g. selam_en.json: who voices whom, and how each line is said).
//
//   node tool/voiceover/generate.mjs <sheet.json> <keyFile> [name,name…]
//
// Run from the project folder. The key is read from a file outside the
// project, so it never ships with the app. Pass clip names to remake only
// those.
//
// A line has either a "speaker" and a "script", or "parts": several
// speakers one after another in one clip (e.g. the narrator, then Meron).
// The sheet's optional "pronounce" map respells words for the voice only
// (the screen text is unchanged).
import { readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const [sheetFile, keyFile, only] = process.argv.slice(2);
if (!sheetFile || !keyFile) {
  console.log('usage: node generate.mjs <sheet.json> <keyFile> [names]');
  process.exit(1);
}
const sheet = JSON.parse(readFileSync(sheetFile, 'utf8'));
const key = readFileSync(keyFile, 'utf8').trim();
const pick = only ? new Set(only.split(',')) : null;

// How words should be said (the screen text is unchanged).
const say = (t) => {
  let out = t
    .replaceAll('telebirr', 'tele-birr')
    .replaceAll(' › ', ', then ')
    .replaceAll('Last Seen & Online', 'Last Seen and Online');
  for (const [word, spoken] of Object.entries(sheet.pronounce ?? {})) {
    out = out.replace(new RegExp(`\\b${word}\\b`, 'g'), spoken);
  }
  return out;
};

const words = (t) => t.replace(/\[[^\]]*\]/g, ' ').split(/\s+/).filter((w) => /\w/.test(w)).length;

async function speak(speaker, script) {
  const cast = sheet.cast[speaker];
  if (!cast) throw new Error(`no cast member "${speaker}"`);
  const res = await fetch(
    `https://api.elevenlabs.io/v1/text-to-speech/${cast.id}?output_format=mp3_44100_128`,
    {
      method: 'POST',
      headers: { 'xi-api-key': key, 'Content-Type': 'application/json', Accept: 'audio/mpeg' },
      body: JSON.stringify({
        text: say(script),
        model_id: sheet.model,
        voice_settings: {
          stability: cast.stability,
          ...(cast.speed ? { speed: cast.speed } : {}),
        },
      }),
    },
  );
  if (!res.ok) throw new Error(`${res.status} ${(await res.text()).slice(0, 200)}`);
  return Buffer.from(await res.arrayBuffer());
}

let failed = 0;
for (const line of sheet.lines) {
  if (pick && !pick.has(line.name)) continue;
  const parts = line.parts ?? [{ speaker: line.speaker, script: line.script }];
  try {
    // MP3 frames of the same format play one after another, so the parts
    // are simply joined.
    const audio = [];
    for (const part of parts) audio.push(await speak(part.speaker, part.script));
    const bytes = Buffer.concat(audio);
    writeFileSync(join(sheet.out, `${line.name}.mp3`), bytes);
    // 128 kbps: seconds from size. Words per second flags odd takes
    // (very slow = a long silence or extra sounds; very fast = words lost).
    const seconds = (bytes.length * 8) / 128000;
    const pace = parts.reduce((n, p) => n + words(p.script), 0) / seconds;
    const flag = pace < 1.2 || pace > 3.6 ? '  <- check' : '';
    const who = parts.map((p) => p.speaker).join('+');
    console.log(
      `ok   ${line.name.padEnd(26)} ${who.padEnd(15)} ${seconds.toFixed(1).padStart(5)} s  ${pace.toFixed(2)} w/s${flag}`,
    );
  } catch (e) {
    failed++;
    console.log(`FAIL ${line.name}: ${e.message}`);
  }
}
console.log(failed ? `${failed} failed` : 'all done');
