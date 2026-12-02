# PPT Reveal: a PowerPoint-like Quarto format

`ppt` is a [Quarto](https://quarto.org) format for Reveal.js presentations with the steady layout of a PowerPoint slide master: titles in a fixed position, ready-made layouts for text, images, code and web pages, callouts that point at things, and fonts and colors from a `_brand.yml` file.

**[Documentation and live examples](https://simenkva.github.io/quarto-ppt/)**

![The example styles talk, midnight and paper](examples/styles.png)

## Installation

You need Quarto 1.7 or later. To start a new presentation from the template:

```bash
quarto use template simenkva/quarto-ppt
```

To add the format to an existing project:

```bash
quarto add simenkva/quarto-ppt
```

## Use

```markdown
---
title: "My presentation"
author: "My name"
date: today
date-format: "D MMMM YYYY"
format: ppt-revealjs
---

## Two columns

:::: {.ppt-columns}

::: {.ppt-column}
Text in the left column.
:::

::: {.ppt-column}
![Caption](image.png)
:::

::::
```

The output is an HTML presentation, not a `.pptx` file. The [documentation](https://simenkva.github.io/quarto-ppt/) shows all layouts and settings. Its source is in [docs](docs).

## License

[MIT](LICENSE)
