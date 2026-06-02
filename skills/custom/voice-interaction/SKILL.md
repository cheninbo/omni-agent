---
name: voice-interaction
description: Voice conversation pipeline — listen, think, speak. STT → agent → TTS
version: "1.0"
author: omni-agent
---

# Voice Interaction Pipeline

Enables natural voice conversation with the assistant. The user speaks, the assistant listens, thinks, and speaks back.

## Architecture

```
USER SPEAKS
  │
  ▼
┌─────────────────────────────────────────────┐
│ STT Layer (Speech-to-Text)                  │
│ ┌───────────────┐  ┌──────────────────────┐ │
│ │ Client-side   │  │ Server-side          │ │
│ │ Web Speech API│  │ whisper.cpp (tiny)   │ │
│ │ (zero deploy) │  │ (~200MB RAM)         │ │
│ └───────────────┘  └──────────────────────┘ │
│ Auto-select: browser available → client     │
│              browser unavailable → server   │
└──────────────────────┬──────────────────────┘
                       │ text
                       ▼
┌──────────────────────────────────────────────┐
│ DeerFlow Agent (think)                       │
│ Process text like any message                │
└──────────────────────┬───────────────────────┘
                       │ response text
                       ▼
┌──────────────────────────────────────────────┐
│ TTS Layer (Text-to-Speech)                   │
│ ┌────────────┐  ┌──────────┐  ┌───────────┐ │
│ │ edge-tts   │  │ VoxCPM   │  │ Browser   │ │
│ │ free API   │  │ 2B local │  │ TTS API   │ │
│ │ zero cost  │  │ 30 lang  │  │ fallback  │ │
│ └────────────┘  └──────────┘  └───────────┘ │
│ Priority: edge-tts → VoxCPM → browser        │
└──────────────────────┬───────────────────────┘
                       │ audio
                       ▼
                  USER HEARS
```

## Voice Modes

### Conversation Mode
Continuous back-and-forth. Assistant listens for pauses to know when the user is done speaking.

### Push-to-Talk Mode
User holds a button (or keyboard shortcut) to speak. Release to send.

### Wake Word Mode
"Hey assistant" → activates listening → processes → responds.

## STT Options

| Option | Resource | Latency | Accuracy | Notes |
|--------|----------|---------|----------|-------|
| Web Speech API | 0 (client) | <100ms | Good | Best option. No deployment needed. |
| whisper.cpp tiny | ~200MB RAM | ~500ms | Good | Offline, works anywhere |
| whisper.cpp base | ~400MB RAM | ~800ms | Better | Better accuracy for non-English |
| VibeVoice-ASR 7B | 14GB VRAM | ~2s | Excellent | Only if GPU available |

Recommended: Client-side Web Speech API for all browsers. Fallback to whisper.cpp tiny.

## TTS Options

| Option | Resource | Latency | Quality | Notes |
|--------|----------|---------|---------|-------|
| edge-tts | 0 (API) | ~300ms | Excellent | Free, Microsoft Edge TTS, 100+ voices |
| Browser TTS | 0 (client) | <100ms | Good | Built-in, no config needed |
| VoxCPM 2B | GPU needed | ~1s | Studio | 30 languages, voice cloning |
| VibeVoice RT 0.5B | GPU needed | ~300ms | Excellent | 9 languages |

Recommended: edge-tts as primary (free, high quality). Browser TTS as instant fallback.

## Voice Design

The assistant's voice is not pre-set. It emerges:

- **Default**: Natural, warm, gender-neutral voice from edge-tts
- **Evolution**: User can ask "speak more calmly" or "use a deeper voice"
- **Context-aware**: Urgent messages get slightly faster pacing; comforting messages get slower, softer
- **Memory**: The assistant remembers voice preferences across sessions

## Streaming Awareness

The TTS layer streams audio as the agent generates text:
1. Agent starts generating response
2. First sentence ready → TTS begins speaking
3. Remaining sentences stream in while speaking continues
4. Natural conversational pacing without waiting for full response

## Integration with Other Skills

- **self-reflection**: Track voice interaction quality (was STT accurate? was TTS natural?)
- **evolution-engine**: If a voice mode consistently underperforms, auto-switch or improve configuration
- **self-research**: Discover new TTS/STT models and evaluate for adoption
