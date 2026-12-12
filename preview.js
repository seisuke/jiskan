const input = document.querySelector("#text");

document.querySelector("#reset").addEventListener("click", () => {
  input.value = input.defaultValue;
  input.dispatchEvent(new Event("input"));
  input.focus();
});

function makeRenderer(font, output, status) {
  const height = font.font_height();
  const letterSpacing = 1;
  const missingGlyph = font.glyph("〓".codePointAt(0));
  const bitmaps = new Map();

  function bitmap(id) {
    if (bitmaps.has(id)) return bitmaps.get(id);
    const canvas = document.createElement("canvas");
    canvas.width = font.glyph_width(id);
    canvas.height = height;
    const ctx = canvas.getContext("2d");
    ctx.fillStyle = "#202524";
    for (let y = 0; y < height; y++) {
      const row = font.glyph_row(id, y);
      for (let x = 0; x < canvas.width; x++) {
        if (row & (1 << (canvas.width - 1 - x))) ctx.fillRect(x, y, 1, 1);
      }
    }
    bitmaps.set(id, canvas);
    return canvas;
  }

  return () => {
    const available = output.clientWidth;
    const lines = document.createDocumentFragment();
    let missing = false;
    for (const line of input.value.split("\n")) {
      const chars = Array.from(line.replaceAll("\t", "    "), ch => ch.codePointAt(0));
      let images = [];
      let width = 0;

      function finishLine() {
        const canvas = document.createElement("canvas");
        canvas.width = Math.max(1, width);
        canvas.height = height + height / 2;
        const ctx = canvas.getContext("2d");
        for (const { image, x } of images) {
          ctx.drawImage(image, x, 0);
        }
        lines.append(canvas);
        images = [];
        width = 0;
      }

      for (let i = 0; i < chars.length; i++) {
        let id = i + 1 < chars.length ? font.glyph_pair(chars[i], chars[i + 1]) : 0;
        if (id) i++;
        else id = font.glyph(chars[i]);
        if (!id) missing = true;
        const image = bitmap(id || missingGlyph);
        if (width && width + letterSpacing + image.width > available) finishLine();
        const x = width ? width + letterSpacing : 0;
        images.push({ image, x });
        width = x + image.width;
      }
      finishLine();
    }
    output.replaceChildren(lines);
    status.textContent = missing ? "未収録の文字を「〓」で表示しています。" : "";
  };
}

async function startPreview(section) {
  const output = section.querySelector(".pixels");
  const status = section.querySelector(".status");
  status.textContent = "読み込み中…";
  try {
    const response = await fetch(`./wasm/jiskan${section.dataset.size}.wasm`);
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    const { instance } = await WebAssembly.instantiate(await response.arrayBuffer());
    const render = makeRenderer(instance.exports, output, status);
    render();
    input.addEventListener("input", render);
    let width = output.clientWidth;
    new ResizeObserver(() => {
      if (width === output.clientWidth) return;
      width = output.clientWidth;
      render();
    }).observe(output);
  } catch (error) {
    status.textContent = "フォントを読み込めませんでした。";
    console.error(error);
  }
}

document.querySelectorAll(".preview").forEach(startPreview);
