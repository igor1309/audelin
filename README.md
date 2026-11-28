# Audelin

A native macOS call recorder with a floating, selectable live transcript.
Audio and speech recognition run locally. The interface supports English
and Russian, with light and dark appearances.

![Floating live transcript with speaker symbols](screenshots/live.png)

- Record microphone and call audio as separate tracks.
- Follow the live transcript with separate speaker symbols and timestamps.
- Select and hold a passage while the conversation continues.
- Scroll back without the viewport jumping; return to live text when ready.
- Resize the panel to fit beside a call window.
- Name remote speakers in browser calls, with a browser extension.
- Browse, rename and search saved calls and transcripts, and organize them with tags.
- Make notes with configurable templates through a local Claude CLI; switch
  between current and previous notes. The CLI may send the transcript to its
  configured service; audio recording and speech recognition stay on the Mac.
- Make a transcript again from saved audio while keeping the previous one.
- Merge call fragments or split a call at a chosen point while preserving its files.

![Held passage and paused transcript](screenshots/held.png)

The screenshots show the actual panel rendered with synthetic conversation
text, without recording a real call. This is an experimental app. A signed,
notarized build is published weekly on the
[Releases](https://github.com/igor1309/audelin/releases/latest) page; it needs
macOS 26 or later. You can also build it from source.

## Saved calls and notes

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="screenshots/calls-notes-dark.png">
  <img alt="Calls and notes in English with synthetic demo content" src="screenshots/calls-notes-light.png">
</picture>

The calls window keeps recordings, transcripts, tags and notes together.
Notes use a template file you can edit; a previous version remains available
when notes are made again. Making a transcript again uses the saved tracks.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="screenshots/split-dark.png">
  <img alt="Splitting a synthetic call into two parts" src="screenshots/split-light.png">
</picture>

These captures render the production views with invented calls and text.
They do not read a recordings folder or record audio.

## Speaker names in browser calls

A Manifest V3 extension for Chrome and Yandex Browser reads a Telemost call
page's participant tiles and which one is marked as speaking. It reads no
audio or video. Through the browser's native messaging it
reaches a helper inside the app, which relays to the running app over a
local socket. During a recording, a remote row takes the name of the person
shown speaking alone over most of it, drawn in grey italics as a live guess.
Without the extension, recording and transcription work as before and the
far side stays unnamed.

![Remote rows named live from a Telemost call](screenshots/speakers-live.png)

To use it, build and open the app once (below); at each launch it registers
its helper with Chrome and Yandex Browser. Then build the extension:

```sh
cd extension
npm ci
npm run build
```

Open `chrome://extensions` (or `browser://extensions` in Yandex Browser),
turn on developer mode, choose **Load unpacked** and pick `extension/dist`.
Its ID must be `boljabpcnipijdcdjjnmnpbfbdjjodkf`, fixed by the key in
`manifest.json`; the helper accepts only that ID. Join a call at
`telemost.yandex.ru/j/…` while Audelin records.

## Build and run

Requires Apple silicon, macOS 26 and Xcode 26 with Swift 6.2 or later.

```sh
cd macos
AUDELIN_SIGN_IDENTITY=- sh scripts/bundle.sh
open .build/Audelin.app
```

The command creates an ad hoc signed local app. Grant microphone and system
audio recording access in macOS when prompted. Speech models download on
first use; subsequent recognition runs on the Mac. Recordings are stored
in `~/Recordings/Audelin` by default.

## Tests

Both Swift packages build and test independently:

```sh
sh scripts/test-core.sh all
cd macos/App
swift build --build-tests -Xswiftc -O --scratch-path ../.build
sh ../../scripts/swift-test-bounded.sh 180 -Xswiftc -O --scratch-path ../.build
```

Core tests use an optimized debug build. Speech-model setup has a separate
15-minute bound for initial downloads; ordinary tests and model inference
then run separately, each bounded to three minutes. Hardware and permission
dependent tests may skip without access to audio devices.

The extension's tests read saved Telemost pages under jsdom:

```sh
cd extension
npm ci
npm test
```

## Code

`macos/Sources` holds the audio, recognition, recording and UI components.
`macos/App/Sources/Composer` connects them; `macos/App/Sources/Audelin`
is the menu bar application. `extension` holds the browser extension,
and `macos/Sources/BrowserBridge` its side in the app. Speech recognition uses
[FluidAudio](https://github.com/FluidInference/FluidAudio); app composition
uses [swift-imrx](https://github.com/igor1309/swift-imrx).
Bundled fonts retain their own license notices.

MIT licensed; see [LICENSE](LICENSE).
