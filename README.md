# zstd encoder / decoder

A tiny, single-file web tool to **compress text into a Zstandard (zstd) blob** or
**decompress a zstd blob back into text** — entirely in your browser. No server, no
build step, no upload: your data never leaves the page.

![Static HTML](https://img.shields.io/badge/stack-static%20HTML-blue)
![No backend](https://img.shields.io/badge/backend-none-brightgreen)

## Features

- **Decode** — paste a Base64 or hex-encoded zstd blob (or load a `.zst` file) and get the text back.
- **Encode** — type text, pick a compression level (1–22), and get a Base64/hex string or a downloadable `.zst` file.
- **Auto-detect** input encoding (Base64 vs hex) when decoding.
- Shows original → result sizes and the compression ratio.
- Validates the zstd magic number (`28 b5 2f fd`) and gives clear errors.
- `Ctrl/Cmd + Enter` to run; one-click **Copy** and **Download**.
- 100% client-side — safe for sensitive payloads.

## Usage

The tool loads its WebAssembly engine over the network, and Chrome/Edge block that when a
page is opened straight from disk (`file://`). So serve the folder over `http://`:

```bash
# any static server works, e.g.
npx serve .
# or
python -m http.server 8123
```

…then open the printed URL (e.g. <http://localhost:8123>). On **Windows** you can just
double-click **`start.bat`**, which serves the folder and opens your browser for you.

> Firefox often works by double-clicking `index.html` directly, but serving over `http://`
> is the reliable path on every browser.

Then:

1. Choose **Decode** or **Encode**.
2. Paste/type your input (or load a `.zst` file in Decode mode).
3. For Encode, set the **Level** and the **Output as** format (Base64 or Hex).
4. Click the action button (or press `Ctrl/Cmd + Enter`).

## How it works

Compression and decompression run in WebAssembly via
[`@bokuweb/zstd-wasm`](https://github.com/bokuweb/zstd-wasm), loaded on first use from the
jsDelivr CDN. That means the **first** encode/decode needs an internet connection to fetch
the ~350 KB `.wasm`; after that the browser caches it. The page itself is a single static
HTML file with no other dependencies.

The page imports the module from jsDelivr's `+esm` endpoint rather than the package's raw
`dist/web/index.web.js`, because the published build uses extensionless relative imports
(e.g. `./simple/decompress`) that a browser's native module loader can't resolve — only a
bundler or a CDN like jsDelivr's `+esm` / esm.sh rewrites them.

### Going fully offline

The raw published files can't be dropped in as-is (extensionless imports), so bundle the
package into a single browser module, then vendor it alongside the `.wasm`:

```bash
npm i -D @bokuweb/zstd-wasm esbuild
npx esbuild --bundle --format=esm --outfile=vendor/zstd.mjs \
  <(echo "export * from '@bokuweb/zstd-wasm'")
cp node_modules/@bokuweb/zstd-wasm/dist/web/zstd.wasm vendor/zstd.wasm
```

Then point the constants in `index.html` at the local copies:

```js
const MODULE_URL = "./vendor/zstd.mjs";
const WASM_URL   = "./vendor/zstd.wasm";
```

Still serve over `http://` — browsers block WebAssembly fetched from `file://`.

## Limitations

- Handles standard zstd frames. **Dictionary-compressed** data is not supported by the
  default controls.
- Decoded output is interpreted as UTF-8 text; binary payloads will show replacement
  characters.

## License

MIT — see [LICENSE](LICENSE).
