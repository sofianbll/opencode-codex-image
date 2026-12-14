# opencode-codex-image

OpenCode 2 plugin that keeps **`openai/gpt-image-2`** selectable (OpenChamber's *Image model* picker, the
`generate_image` tool) when you sign in to OpenAI with **Codex browser / device code (legacy)**.

## Why

OpenCode drops catalog models marked `deprecated` before its Codex image allowlist runs. `gpt-image-2` is
deprecated on the public API (shutdown 2027-02-10) but still served by the Codex backend, so on a ChatGPT login
OpenCode ends up with no OpenAI image model at all ([anomalyco/opencode#70399](https://github.com/anomalyco/opencode/issues/70399),
closed as not planned in [#66303](https://github.com/anomalyco/opencode/issues/66303)).

## How it works

It patches the live catalog instead of replacing it: if the OpenAI provider has no `gpt-image-2`, it clones a
sibling OpenAI image model (same image API) and points it at `gpt-image-2`. Everything else keeps following the
official catalog. If OpenCode fixes the bug, the model is already there and the plugin does nothing.

## Install

```sh
opencode plugin add github:<you>/opencode-codex-image   # once published
# or, locally, in opencode.jsonc:  "plugins": ["/absolute/path/to/opencode-codex-image"]
```

Restart OpenCode. Needs a **Codex (legacy)** sign-in: *Sign in with ChatGPT* cannot generate images
([OpenAI, preview limitations](https://developers.openai.com/siwc/token-sharing-open-source/preview-limitations)).

## Limits

- The sign-in method is read once at load: restart OpenCode after switching login.
- Unofficial: it relies on the Codex backend still accepting `gpt-image-2`. Images use your ChatGPT plan quota;
  OpenAI's terms apply.
- Tested against OpenCode 2.5.1 with a fake login (model listing only); no real image was generated.

## Test

```sh
CONTROL=1 sh test/verify.sh   # without the plugin: gpt-image-2 missing (the bug)
sh test/verify.sh             # with the plugin: gpt-image-2 listed
```

Runs a throwaway server in an empty environment. No real token, no quota. Set `OC=/path/to/opencode` if needed.
