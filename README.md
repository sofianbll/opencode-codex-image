<p align="center">
  <img src="assets/logo.png" alt="opencode-codex-image logo" width="160" />
</p>

<h1 align="center">opencode-codex-image</h1>

<p align="center">
  <b>Bring <code>gpt-image-2</code> back to OpenCode when you sign in with your ChatGPT (Codex) account.</b><br/>
  A tiny plugin, 28 lines, no dependency. Image generation and editing on your ChatGPT plan, from the chat.
</p>

<p align="center">
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-blue.svg" /></a>
  <img alt="OpenCode 2" src="https://img.shields.io/badge/OpenCode-2.x-6d28d9.svg" />
  <img alt="Dependencies: none" src="https://img.shields.io/badge/dependencies-0-success.svg" />
</p>

> The logo above was generated with this plugin, from the OpenChamber chat, on a ChatGPT plan, in the style of the
> Codex app icon. The generated image sat on a white background; the background was then removed with a flood fill
> so the logo works on light and dark pages (the backend's own transparent mode leaves a rough halo, see
> [tip](#tip-transparent-logos-and-rough-edges)).

---

## Table of contents

1. [The problem in one minute](#the-problem-in-one-minute)
2. [What this plugin does](#what-this-plugin-does)
3. [Install](#install)
4. [Use it](#use-it)
5. [What the Codex image backend really does](#what-the-codex-image-backend-really-does)
6. [Choosing the image size (important)](#choosing-the-image-size-important)
7. [Tip: transparent logos and rough edges](#tip-transparent-logos-and-rough-edges)
8. [How it works](#how-it-works)
9. [Troubleshooting](#troubleshooting)
10. [Limits and honest caveats](#limits-and-honest-caveats)
11. [Test it yourself](#test-it-yourself)
12. [Uninstall](#uninstall)

---

## The problem in one minute

You sign in to OpenAI with your ChatGPT account (**Codex browser** or **Codex device code**, both marked *legacy*
in OpenCode) and open the image model picker. There is **no OpenAI image model**, even though the Codex backend
still draws images for your plan.

Why? Two rules of OpenCode 2 run in the wrong order:

```mermaid
flowchart LR
    A["Public catalog<br/><code>gpt-image-2</code> = deprecated<br/>(public API shuts down 2027-02-10)"] --> B["Step 1<br/>drop every deprecated model"]
    B --> C["Step 2<br/>Codex allowlist keeps only<br/><code>gpt-image-2</code>"]
    C --> D["Nothing left.<br/>No OpenAI image model."]
    style D fill:#fee2e2,stroke:#dc2626,color:#7f1d1d
```

The allowlist names a model that step 1 already removed. OpenCode closed the report as *not planned*
([#66303](https://github.com/anomalyco/opencode/issues/66303)) and a newer one is still open
([#70399](https://github.com/anomalyco/opencode/issues/70399)).

## What this plugin does

It puts `gpt-image-2` back into the OpenAI model list, **only when it is missing**. Everything else keeps following
the official catalog. If OpenCode fixes the bug one day, the model is already there and the plugin does nothing.

| | Without the plugin | With the plugin |
|---|---|---|
| Image model picker (Codex login) | no OpenAI model | `openai/gpt-image-2` |
| Cost | n/a | covered by your ChatGPT plan |
| Files changed on your machine | n/a | none (one line in your OpenCode config) |

## Install

You need:

- **OpenCode 2.x** (tested on 2.5.1, the server bundled with OpenChamber).
- A **Codex (legacy)** sign-in for OpenAI. *Sign in with ChatGPT* cannot generate images, according to
  [OpenAI's own preview limitations](https://developers.openai.com/siwc/token-sharing-open-source/preview-limitations).

**Option 1: with the OpenCode CLI**

```sh
opencode plugin add github:sofianbll/opencode-codex-image
```

**Option 2: in your config** (`opencode.jsonc`), for example from OpenChamber's settings:

```jsonc
{
  "plugins": ["github:sofianbll/opencode-codex-image"]
}
```

Then:

1. **Restart OpenCode** (or OpenChamber). The sign-in method is read once, when the plugin loads.
2. In OpenChamber, open **Settings > General > OpenChamber Tools > Image model** and pick `openai/gpt-image-2`.

## Use it

Just ask for an image in the chat. For OpenChamber, the image tool uses the model you picked.

For the best result, **write the size in your prompt** (see the next section):

> A flat vector logo of a lighthouse at dusk. Generate the image with a width of 1254 pixels and a height of 1254 pixels (1:1 aspect ratio).

Supported out of the box, all measured on a real account:

- **Generation** from a text prompt.
- **Editing** with one or two reference images.
- **Transparent background** (a real RGBA PNG).

## What the Codex image backend really does

Measured on 2026-12-14, through OpenCode and directly on
`chatgpt.com/backend-api/codex/images/{generations,edits}`.

| What you send | Does the backend use it? |
|---|---|
| `model` | **No.** Any name, even an invented one, is served by `gpt-image-2-codex`. |
| `size`, `quality`, `n`, `output_format`, `output_compression`, `moderation`, `style`, `response_format` | **No.** Ignored, and not rejected. You always get **one PNG at 1536x1024**, with a quality the backend chooses (low, or medium with a transparent background). |
| `background: "transparent"` | **Yes.** Real RGBA PNG. Slower (about 20 to 30 seconds). |
| Reference images (edit) | **Yes.** One and two images work. |
| **The size written in the prompt text** | **Yes.** See below. |

So there is **one** image model on this route (`gpt-image-2-codex`), and the picker shows it as `gpt-image-2`.
Newer names in the public catalog (`gpt-image-2.5-*`, `2.6-*`) would not change anything: the backend ignores the
model field.

## Choosing the image size (important)

The backend reads the size **from the prompt**, like an instruction, and ignores the `size`, `aspect` and
`resolution` settings. In OpenChamber, the *aspect* and *resolution* arguments therefore have **no effect** on a
Codex login (you always get 1536x1024).

Add this sentence to your prompt (replace the numbers and the ratio):

```text
Generate the image with a width of 1672 pixels and a height of 941 pixels (16:9 aspect ratio).
```

Results we measured:

| Ratio | Words in the prompt | Image you get |
|---|---|---|
| 1:1 | 1254 x 1254 | 1254 x 1254 |
| 3:2 | 1536 x 1024 | 1536 x 1024 |
| 2:3 | 1024 x 1536 | 1024 x 1536 |
| 4:3 | 1448 x 1086 | 1448 x 1086 |
| 3:4 | 1086 x 1448 | 1086 x 1448 |
| 16:9 | 1672 x 941 | 1672 x 941 |
| 9:16 | 941 x 1672 | 941 x 1672 |
| 21:9 | 2560 x 1097 | 1915 x 821 |
| 1:4 | 512 x 2048 | 724 x 2172 |

Pixel counts stay around 1.5 million: the backend keeps the ratio and picks the size. Quality words such as
"ultra detailed, 4K" do **not** force a higher quality.

> **Tip:** the third-party plugin [`opencode-gpt-imagegen`](https://github.com/yuji-hatakeyama/opencode-gpt-imagegen)
> adds this sentence for you through its own `gpt_imagegen` tool. It is a separate tool, not the OpenChamber picker.
> Both can live side by side.

## Tip: transparent logos and rough edges

`background: "transparent"` works, but the **edge of the cut-out is damaged**: a grey halo and noise around the shape.
We saw it on the logo of this very repo. Same prompt, two runs:

| Run | What we asked | Result |
|---|---|---|
| 1 | "transparent background around the cloud" | Real transparency, but a **rough, noisy halo** around the whole shape. Not usable. |
| 2 | "solid pure white background, fully opaque" | **Clean edges.** Then the white was removed afterwards (below). Used as the logo. |

So for a logo, an icon or a sticker: **generate on a plain white background, then remove the white yourself.** You can
ask your agent to do it with [Pillow](https://python-pillow.org/) (a standard Python image library). Copy this to it:

> Remove the plain white background of `logo-white.png` (white connected to the image border only), keep the shape's
> edge clean, and save a transparent PNG as `logo.png`. Use Pillow in a throwaway virtual environment, then show me
> the result on a dark and on a light background.

<details>
<summary>The script our agent used (about 20 lines, tested on the logo of this repo)</summary>

```python
"""Remove a plain white background connected to the image border. Usage: python remove_white_bg.py in.png out.png"""
import sys
from collections import deque
from PIL import Image, ImageFilter

src, out = sys.argv[1], sys.argv[2]
im = Image.open(src).convert("RGBA")
w, h = im.size
px = im.load()
is_bg = lambda x, y: min(px[x, y][:3]) >= 238  # near white on every channel

seen = bytearray(w * h)
queue = deque([(x, y) for x in range(w) for y in (0, h - 1)] + [(x, y) for y in range(h) for x in (0, w - 1)])
while queue:
    x, y = queue.popleft()
    if 0 <= x < w and 0 <= y < h and not seen[y * w + x] and is_bg(x, y):
        seen[y * w + x] = 1
        queue.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))

alpha = Image.new("L", (w, h), 255)
alpha.putdata([0 if seen[i] else 255 for i in range(w * h)])
# erode by 1 px to drop the light fringe, then soften the edge slightly
im.putalpha(alpha.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8)))
im.save(out)
```

Install Pillow in a throwaway environment so nothing touches your system:

```sh
python3 -m venv /tmp/imgenv && /tmp/imgenv/bin/pip install pillow
/tmp/imgenv/bin/python remove_white_bg.py logo-white.png logo.png
```

Limit: it removes white that touches the border. A white part **inside** the shape is kept (which is what you want
for a white glyph), but a design with a white area that reaches the border would lose it.

</details>

## How it works

```mermaid
sequenceDiagram
    participant You as You (chat)
    participant OC as OpenCode server
    participant P as This plugin
    participant B as Codex backend

    Note over OC,P: At startup
    P->>OC: Is the active OpenAI sign-in Codex (legacy)?
    P->>OC: Is gpt-image-2 missing from the OpenAI models?
    P->>OC: Add it (copy of a sibling image model)
    Note over You,B: When you ask for an image
    You->>OC: generate image (openai/gpt-image-2)
    OC->>B: images/generations with your ChatGPT token
    B-->>OC: PNG (model: gpt-image-2-codex)
    OC-->>You: image saved
```

The whole plugin is [`index.js`](index.js). It does three things:

1. Checks that the active OpenAI connection is **Codex browser** or **Codex device code**. Otherwise it stays idle.
2. Looks at the OpenAI provider: if `gpt-image-2` is already there, it stops.
3. Otherwise it copies a sibling OpenAI image model (same image API) under the name `gpt-image-2`. OpenCode's own
   Codex rules then apply to it, including a zero cost because your plan covers usage.

It makes no network call and never stores or sends your token. To check the sign-in method it asks OpenCode for the
active OpenAI connection and only looks at its type; the image request itself is made by OpenCode, as for any other model.

## Troubleshooting

| Symptom | Cause | What to do |
|---|---|---|
| `gpt-image-2` is not in the picker | OpenCode was not restarted, or the sign-in is not Codex (legacy) | Restart OpenCode. Check the active OpenAI connection is *Codex browser* or *device code*. |
| Still missing after switching sign-in | The sign-in method is read once at load | Restart OpenCode again. |
| "Model not found" right after launch | The catalog needs about 3 seconds to load | Wait a few seconds and retry. |
| `aspect` or `resolution` change nothing | The backend ignores them | Write the size in the prompt, see [above](#choosing-the-image-size-important). |
| Requests fail with a plan or usage error | Your ChatGPT plan quota or workspace limits | Check your plan usage in ChatGPT settings. |
| You use *Sign in with ChatGPT* | OpenAI does not support image generation with it | Connect OpenAI with *Codex device code (legacy)* instead. |

## Limits and honest caveats

- **Unofficial.** It relies on the Codex backend still accepting the request. OpenAI can change it without notice,
  and OpenCode says the Codex legacy sign-in will probably be removed one day.
- **Your quota.** Images use your ChatGPT plan quota. OpenAI's terms of use apply to how you use it.
- **One model, fixed behavior.** Size, quality and count are chosen by the backend, as shown above.
- **Transparent backgrounds have rough edges.** `background: "transparent"` returns a real RGBA PNG, but the cut-out
  edge can show a faint halo or noise. See the [tip](#tip-transparent-logos-and-rough-edges).
- **A short blank at startup.** For about 3 seconds after OpenCode starts, image requests can answer "Model not found".
- **Tested on OpenCode 2.5.1** only. It uses the documented plugin API (`ctx.provider.transform`).

## Test it yourself

```sh
CONTROL=1 sh test/verify.sh   # without the plugin: gpt-image-2 is missing (the bug)
sh test/verify.sh             # with the plugin: gpt-image-2 is listed
SPEC=github:sofianbll/opencode-codex-image sh test/verify.sh   # install from the link, then check
```

The script starts a **throwaway OpenCode server** in an empty environment, with a **fake** sign-in. It uses no real
token and no quota (it only lists models). Set `OC=/path/to/opencode` if `opencode` is not on your `PATH`.

## Uninstall

Remove `"github:sofianbll/opencode-codex-image"` from the `plugins` list of your OpenCode config and restart.
The plugin changes nothing else on your machine.

## License

[MIT](LICENSE). Not affiliated with OpenAI or OpenCode.
