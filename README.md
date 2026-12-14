# opencode-codex-image

OpenCode 2 plugin that keeps **`openai/gpt-image-2`** selectable (OpenChamber's *Image model* picker, the
`generate_image` route) when you sign in to OpenAI with **Codex browser / device code (legacy)**.

## Why

OpenCode drops catalog models marked `deprecated` before its Codex image allowlist runs. `gpt-image-2` is
deprecated on the public API (shutdown 2027-02-10) but still served by the Codex backend, so on a ChatGPT login
OpenCode ends up with no OpenAI image model at all ([anomalyco/opencode#70399](https://github.com/anomalyco/opencode/issues/70399),
closed as not planned in [#66303](https://github.com/anomalyco/opencode/issues/66303)).

## How it works

It patches the live catalog instead of replacing it: if the OpenAI provider has no `gpt-image-2`, it clones a
sibling OpenAI image model (same image API) into the provider inventory and points it at `gpt-image-2`. OpenCode's
own Codex rules then apply to it (cost zero, plan-covered). If OpenCode fixes the bug, the model is already there
and the plugin does nothing.

## Install

```sh
opencode plugin add github:<you>/opencode-codex-image   # once published
# or, locally, in opencode.jsonc:  "plugins": ["/absolute/path/to/opencode-codex-image"]
```

Restart OpenCode. Needs a **Codex (legacy)** sign-in: *Sign in with ChatGPT* cannot generate images
([OpenAI, preview limitations](https://developers.openai.com/siwc/token-sharing-open-source/preview-limitations)).

## What the Codex image backend really does (measured, 2026-12-14)

Tested end to end through OpenCode and directly on `chatgpt.com/backend-api/codex/images/{generations,edits}`.

| Request field | Honored? |
|---|---|
| `model` | No. Any name, even an invented one, is served by `gpt-image-2-codex`. |
| `size`, `quality`, `n`, `output_format`, `output_compression`, `moderation`, `style`, `response_format` | No. Always one PNG, `1536x1024`, quality chosen by the backend (low, or medium with a transparent background). Invalid values are not rejected. |
| `background: "transparent"` | **Yes.** Real RGBA PNG (slower, about 20-30 s). |
| Reference images (`edits`) | **Yes.** 1 and 2 images work. |
| Size **written in the prompt** | **Yes.** See below. |

Consequence: OpenChamber's `aspect` and `resolution` arguments are ignored (always `1536x1024`), and a plugin
cannot fix that, because OpenCode's plugin hooks do not see the image route. Put the size in the prompt instead:

```
<your prompt> Generate the image with a width of 1672 pixels and a height of 941 pixels (16:9 aspect ratio).
```

That gave the exact size for `1254x1254`, `1536x1024`, `1024x1536`, `1448x1086`, `1086x1448`, `1672x941`, `941x1672`,
and free ratios (`21:9` gave `1915x821`, `1:4` gave `724x2172`). Quality words in the prompt do not force a higher quality.

## Limits

- The sign-in method is read once at load: restart OpenCode after switching login.
- For about 3 seconds after OpenCode starts, `generate` can answer "Model not found" while the catalog loads.
- Unofficial: it relies on the Codex backend still accepting the request. Images use your ChatGPT plan quota;
  OpenAI's terms apply.

## Test

```sh
CONTROL=1 sh test/verify.sh   # without the plugin: gpt-image-2 missing (the bug)
sh test/verify.sh             # with the plugin: gpt-image-2 listed
```

Runs a throwaway server in an empty environment. No real token, no quota (listing only). Set `OC=/path/to/opencode`
if needed.
