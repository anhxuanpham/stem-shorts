# TTS — reference for generate-vo.mjs

edge-tts (Microsoft Edge neural TTS via CLI), free, no API key, no cost. Replaced MiniMax
(via `ai-multimodal`) after the first video hit its `1008 insufficient balance` error —
decision recorded in
`plans/reports/free-tts-fallback-260731-1632-edge-tts-decision-report.md`. edge-tts is the
engine going forward, not a one-off fallback.

## Why edge-tts, not MiniMax

Already installed (`~/.local/bin/edge-tts` v7.2.8), needs no API key, costs nothing. It's
an unofficial reverse-engineered API with no SLA — acceptable for this series, but it
occasionally drops a request (`NoAudioReceived`); `generate-vo.mjs.template` retries each
line up to 3 times with a short backoff before failing the whole run. This retry was
discovered necessary in production, not a theoretical precaution.

```bash
edge-tts --voice vi-VN-NamMinhNeural --rate +20% --text "..." --write-media out.mp3
```

## Voice

`vi-VN-NamMinhNeural` (male) is the default, set via `EDGE_TTS_VOICE` in root `.env`. If a
project's channel needs a different voice, override `EDGE_TTS_VOICE` there — pick by ear
from a generated sample, don't assume the default fits every channel.

## Rate

`edge-tts` exposes `--rate` directly (format `+0%`, `-10%`, `+20%`, etc.) — an actual
advantage over the old MiniMax CLI, which had no rate flag at all. Default `+20%` (set via
`EDGE_TTS_RATE` in root `.env`) — measured to cut clip length ~16% versus `+0%` on the same
sentence, without sounding rushed. **This is the correct lever for a video's total
duration** — see SKILL.md Bước 4 for why gaps between lines must stay fixed instead.
Override per-project in `.env` if a channel's pacing needs to differ; don't touch rate
per-line in code.

## Duration measurement

After download, measure real clip length with `ffprobe` (not an estimate) —
`generate-vo.mjs.template` does this end-to-end (generate → download → measure → write
`assets/vo/durations.json`).

## Retry behavior

`edge-tts` occasionally returns `NoAudioReceived` for no discernible reason — retry logic (3
attempts, 1s/2s backoff) is baked into `generate-vo.mjs.template`'s `generateSpeech()`. If a
line still fails after 3 attempts, the whole script throws and stops — don't silently skip a
failed line, the video would end up missing narration for it.

## Pronunciation check

If the script has English/technical terms, generate a test line first and confirm
pronunciation with the user before finalizing. Fix only the TTS input text (phonetic
Vietnamese spelling, e.g. "Dev" → "Đép") in `generate-vo.mjs` if wrong — on-screen captions
in `index.html` keep the real spelling.

## Reliability caveat

Unofficial API — no SLA, could break if Microsoft changes the backing service. If
`generate-vo.mjs` starts failing outright (not just an occasional retry), that's a signal the
API changed, not a code bug — report it to the user rather than trying workarounds.
