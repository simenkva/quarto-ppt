// Copies the extension, the template and the example styles into the website
// project before rendering, so that the website always shows the current ones.
// Quarto runs this with its bundled Deno; see pre-render in _quarto.yml.
import { copySync } from "stdlib/fs";
import { dirname, fromFileUrl, join } from "stdlib/path";

const docs = dirname(fromFileUrl(import.meta.url));
for (const name of ["_extensions", "assets", "examples", "template.qmd"]) {
  const target = join(docs, name);
  try {
    Deno.removeSync(target, { recursive: true });
  } catch (error) {
    if (!(error instanceof Deno.errors.NotFound)) throw error;
  }
  copySync(join(docs, "..", name), target);
}
