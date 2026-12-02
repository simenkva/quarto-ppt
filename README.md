# PPT Reveal: a PowerPoint-like Quarto format

`ppt` is a [Quarto](https://quarto.org) format extension for conventional, slide-master-like Reveal.js presentations. It supplies a fixed upper-left title region, a bounded content region, consistent margins, restrained transitions, reusable layouts, positioned callouts, and centralized design tokens.

Requires Quarto 1.7 or later.

## Installation

To start a new presentation from the template, which has one slide for each layout:

```bash
quarto use template simenkva/quarto-ppt
```

To add the format to an existing project, run this from the project root:

```bash
quarto add simenkva/quarto-ppt
```

Both commands also accept a path to a local clone, for example `quarto add ~/Code/quarto-ppt`.

Then select the format in the document or in `_quarto.yml`:

```yaml
format:
  ppt-revealjs: default
```

The name is `ppt-revealjs`, not `ppt`, because Quarto custom formats keep the name of their base format as a suffix. The output is an HTML presentation, not a `.pptx` file.

## Repository structure

```text
_extensions/ppt/
├── _extension.yml                # format defaults
├── normalize-layout-headings.lua # prevents layout subheads becoming slides
├── ppt-callout.lua               # transforms .ppt-callout divs into positioned callouts
├── ppt-callout.js                # resolves target=/relx=/rely= anchor positions at runtime
├── incremental-top.lua           # builds only the top level of a list
├── theme.scss                    # type, color, tables, code, equations
└── layouts.scss                  # slide geometry, layouts, footer, utilities
examples/                         # example styles based on _brand.yml
template.qmd                      # one slide per layout; starting point and visual test
assets/example.svg                # placeholder image used by the template
```

The format filter converts level-three headings inside layout regions into accessible, styled subheadings. This preserves convenient `###` Markdown while preventing Reveal from treating column and box headings as nested vertical slides.

## Customization

### Fonts and colors with `_brand.yml`

Fonts and colors are set with a standard [Quarto brand file](https://quarto.org/docs/authoring/brand.html). Put a file named `_brand.yml` next to your presentation, or in the project root, and it is used automatically:

```yaml
color:
  background: "#FFFFFF"
  foreground: "#222222"
  primary: "#3EAF3E"

typography:
  fonts:
    - family: Source Serif 4
      source: google
    - family: Roboto Condensed
      source: google
  base: Source Serif 4
  headings:
    family: Roboto Condensed
    weight: 500
```

All settings are optional. These are used:

| Brand setting | Effect |
|:--|:--|
| `color.primary` | Accent: bullets, links, lines, callouts, section slides |
| `color.background`, `color.foreground` | Slide background and text |
| `color.link` or `typography.link.color` | Links, if they should differ from the accent |
| `typography.base` | Text font (`family`), `size`, `weight` and `line-height` |
| `typography.headings` | Heading `family`, `weight`, `color` and `line-height` |
| `typography.monospace` | Code font (`family`), `color` and `background-color` |
| `logo` | Logo in the lower right corner |

When a main color is set, the colors of boxes, tables, code, borders and section slides are derived from the main colors. Dark backgrounds work too. Without brand colors, the extension's own blue palette is used.

A relative text size such as `1.1rem` is relative to the normal slide text size of 38px. A `line-height` chosen for a website is often too large for slides; leave it out to use the extension's own.

Colors in `color.palette` can be used in `custom.scss` and in slides as `var(--brand-name)`.

### Example styles

The [examples](examples) directory has three styles. To use one, copy its `_brand.yml`, and for `talk` also `custom.scss`, next to your presentation.

| Style | Description |
|:--|:--|
| [talk](examples/talk) | Serif text, condensed headings, green accent and violet callouts |
| [midnight](examples/midnight) | Light text on a dark background; use it with `highlight-style: dracula` |
| [paper](examples/paper) | Warm background with a deep red accent |

![The talk, midnight and paper styles](examples/styles.png)

### Other settings with `custom.scss`

Spacing, sizes and the colors of individual elements are not part of the brand format. They are CSS custom properties that you can override in your own `custom.scss`, which takes precedence over the brand.

Reusable SCSS defaults are declared with `!default`; commonly adjusted values are also exposed as CSS custom properties. The main properties are:

```scss
.reveal {
  --ppt-body-font: "Aptos", "Aptos Display", Arial, Helvetica, sans-serif;
  --ppt-heading-font: "Aptos Display", "Aptos", Arial, Helvetica, sans-serif;
  --ppt-mono-font: "SFMono-Regular", Consolas, "Liberation Mono", Menlo, monospace;
  --ppt-math-font: "STIX Two Math", "Latin Modern Math", "Cambria Math", math; /* MathML only */
  --ppt-body-weight: 400;
  --ppt-heading-weight: 600;
  --ppt-heading-line-height: 1.08;
  --ppt-root-font-size: 38px;
  --ppt-heading-color: #17365d;
  --ppt-body-color: #20252b;
  --ppt-accent: #0f6cbd;
  --ppt-link-color: var(--ppt-accent);
  --ppt-muted: #68717b;
  --ppt-slide-bg: #ffffff;
  --ppt-pad-x: 72px;
  --ppt-pad-y: 48px;
  --ppt-title-height: 74px;
  --ppt-title-gap: 24px;
  --ppt-column-gap: 42px;
  --ppt-footer-height: 42px;
  --ppt-figure-caption-gap: 0.28em;
  --ppt-figure-caption-size: 0.52em;
  --ppt-source-font-size: 0.42em;
  --ppt-background-message-size: 1.95em;
  --ppt-background-message-max-width: 78%;
  --ppt-border: #d6dde5;
  --ppt-radius: 12px;
  --ppt-title-border-width: 11px;
  --ppt-statement-border-width: 0.18em;

  /* Semantic color tokens */
  --ppt-surface: #f8fafc;
  --ppt-blockquote-bg: #f6f9fc;
  --ppt-table-header-bg: #edf3f8;
  --ppt-table-stripe-bg: var(--ppt-surface);
  --ppt-inline-code-bg: #eef3f8;
  --ppt-inline-code-color: var(--ppt-heading-color);
  --ppt-code-block-bg: #f5f7fa;
  --ppt-content-box-bg: var(--ppt-surface);
  --ppt-section-bg: #102a43;
  --ppt-section-text: #ffffff;
  --ppt-section-muted: #cbd9e7;
  --ppt-background-image-overlay: transparent;
  --ppt-background-message-text-color: #ffffff;
  --ppt-background-message-text-bg: transparent;
  --ppt-transparent: transparent;
  --ppt-title-accent: var(--ppt-accent);
  --ppt-statement-accent: var(--ppt-accent);
  --ppt-debug: #d13438;
  --ppt-debug-title-bg: rgb(209 52 56 / 8%);
  --ppt-debug-title-outline: rgb(209 52 56 / 55%);
  --ppt-debug-content-bg: rgb(15 108 189 / 6%);
  --ppt-debug-content-outline: rgb(15 108 189 / 55%);
}
```

All SCSS rules consume these tokens; literal color values are confined to the `theme.scss` defaults and project-level overrides.

The corresponding compile-time defaults are `$ppt-title-border-width` and `$ppt-statement-border-width` in `theme.scss`. The CSS properties allow either width to be changed for one project or slide without recompiling the extension.

Put overrides in a `custom.scss` file in your own project, and add it to the theme list:

```yaml
format:
  ppt-revealjs:
    theme:
      - custom.scss
```

Quarto adds it to the extension's own SCSS files. The file must start its CSS rules with a `/*-- scss:rules --*/` line:

```scss
/*-- scss:rules --*/

.reveal {
  --ppt-accent: #3eaf3e;
  --ppt-root-font-size: 36px;
}
```

### Fonts for offline use

Fonts with `source: google` or `source: bunny` are loaded from the internet when the presentation is shown. To present offline, put the font files in your project and define them in a CSS file, for example `fonts/fonts.css`:

```css
@font-face {
  font-family: "Source Serif 4";
  src: url("SourceSerif4-Regular.woff2") format("woff2");
  font-weight: 400;
}
```

Include the CSS file in the presentation:

```yaml
format:
  ppt-revealjs:
    css: fonts/fonts.css
```

Then use the family name in `_brand.yml`, without listing it under `fonts`:

```yaml
typography:
  base: Source Serif 4
```

Do not use `source: file` in `_brand.yml` for this: with Reveal.js presentations, Quarto 1.9 does not resolve the font paths correctly. In a Quarto project, list the font directory under `project: resources:` so that it is copied to the output directory.

Keep the font license files with the bundled fonts.

Equations use their own font. With `html-math-method: mathml`, it is set by `--ppt-math-font`, and STIX Two Math is used if it is available; the `talk` style shows how to load it.

## Layouts

- `.slide-content`: standard title-and-content slide.
- `.ppt-columns`: two columns; child regions use `.ppt-column`.
- `.ratio-33-67`, `.ratio-40-60`, `.ratio-60-40`, `.ratio-67-33`: preset column proportions.
- `.layout-text-image`: text followed by a contained image.
- `.layout-image-text`: contained image followed by text.
- `.layout-two-boxes`: two bordered `.content-box` regions.
- `.auto-height`: add to `.layout-two-boxes` to make the boxes only as tall as their content, so that text placed after the boxes fits on the slide. Without it, the boxes fill the content area.
- `.layout-full-figure`: large contained figure with optional caption.
- `.layout-background-image`: normal title-and-content layout over a full-slide Reveal background.
- `.layout-background-message`: full-slide background image with a centered title-sized message.
- `.layout-statement`: vertically centered `.statement` below the normal title.
- Level-1 headings (`# Section title`): dark section breaks; footer and slide number are hidden.
- `.technical-content`: compact region for equations, code, or tables.
- `.source-column`: add to a `.ppt-column` holding one code block; the block fills the column and scrolls.
- `.logo-column`: add to a `.ppt-column` holding logos or icons; they are stacked and centered.
- `.iframe-column`, `.iframe-fill`, `.video-slide`, `.video-only`: see [Embedded web pages and videos](#embedded-web-pages-and-videos).
- `#title-slide`: the automatically generated title slide is styled by the extension.

A level-1 heading starts a horizontal Reveal section. The following level-2
slides become its vertical children until the next level-1 heading.

Paste-ready examples of the layouts are in [template.qmd](template.qmd).

Images in `.layout-image` and `.layout-full-figure` are contained by default,
including portrait images. Standard Markdown captions are optional:

```markdown
![Optional caption](assets/example.png)
```

For alternative text without a visible caption, use an empty Markdown label
and `fig-alt`:

```markdown
![](assets/example.png){fig-alt="Accessible image description"}
```

Both forms reserve the correct amount of space inside the image region. The
caption gap and type size are exposed as `--ppt-figure-caption-gap` and
`--ppt-figure-caption-size`.

### Background image with normal slide content

Use `.layout-background-image` when a background image should replace the
ordinary slide surface without changing the slide's title-and-content layout:

```markdown
## Ordinary slide title {.layout-background-image background-image="assets/background.jpg"}

::: {.slide-content}

- Normal slide content
- Existing columns and layout helpers still work

:::
```

The class preserves the normal padding, title position, footer, slide number,
and content layouts. It only makes the slide surface transparent so Reveal's
managed background becomes visible. Reveal centers the image and uses `cover`
by default; `background-size`, `background-position`, and the other Reveal
background attributes can still be set on the heading.

For a busy image, add a translucent overlay without introducing a content box:

```markdown
## Readable content {.layout-background-image background-image="assets/background.jpg" style="--ppt-background-image-overlay: rgb(255 255 255 / 72%);"}
```

The default value of `--ppt-background-image-overlay` is `transparent`. Text
colors can be changed for one slide with the existing `--ppt-heading-color`,
`--ppt-body-color`, and `--ppt-muted` properties.

### Background-message slide

Use the slide heading as the message and supply the image through Quarto's
Reveal background attributes:

```markdown
## A central message {.layout-background-message background-image="assets/background.jpg"}
```

The message uses `--ppt-heading-font`, `--ppt-heading-weight`, and the title
slide's type size. The following tokens can be changed globally in
`custom.scss` or scoped to one heading with a `style` attribute:

```scss
--ppt-background-message-text-color: #ffffff;
--ppt-background-message-text-bg: transparent;
--ppt-background-message-size: 1.95em;
--ppt-background-message-max-width: 78%;
--ppt-background-message-padding: 0.2em 0.34em;
```

For a single slide, set the text colors on the slide heading:

```markdown
## A central message {.layout-background-message background-image="assets/background.jpg" style="--ppt-background-message-text-color: white; --ppt-background-message-text-bg: rgb(0 0 0 / 55%);"}
```

The text background is transparent by default and never colors the background
image. Set it to an opaque or alpha color when the message itself needs a
readability box. The older `--ppt-background-message-fg` and
`--ppt-background-message-bg` names remain supported as aliases. This layout
automatically hides the footer and slide number. Reveal's background defaults
already center the image and scale it with `cover`, so those attributes only
need to be added when a slide should behave differently.

### Embedded web pages and videos

Add `.iframe-column` to a column to fill it with a live web page. A paragraph
after the iframe becomes its caption:

```markdown
::: {.ppt-column .iframe-column}

<iframe src="https://quarto.org/" loading="lazy"></iframe>

[quarto.org](https://quarto.org/)

:::
```

Add `.iframe-fill` to the slide heading to let an iframe fill the whole area
below the title:

```markdown
## Slide title {.iframe-fill}

<iframe src="https://quarto.org/" loading="lazy"></iframe>
```

For a page that covers the complete slide, use Reveal's background iframe. The
footer and slide number are hidden, and clicks reach the page:

```markdown
## {background-iframe="https://quarto.org/" background-interactive="true"}
```

Some websites do not allow embedding and show an empty frame.

Wrap a video in `.video-slide` to fit it to the content area. Add `.video-only`
to an empty heading to use the complete slide:

```markdown
## {.video-only}

::: {.video-slide}
{{< video assets/movie.mp4 >}}
:::
```

## Incremental lists

Quarto's `.incremental` reveals every list item separately, including nested
ones. Use `.incremental-top` to reveal only the top-level items one by one, each
together with its sub-items:

```markdown
::: {.incremental-top}

- First point
  - Appears together with the first point
- Second point

:::
```

## Positioned callouts

`.ppt-callout` draws a rectangular callout box with a leader line, both
positioned in a 0–100 coordinate system relative to the full Reveal.js
slide — not to an individual image, column, or content block. It renders
only for `revealjs`-derived formats (`ppt-callout.lua` is registered under
`contributes.formats.revealjs` in `_extension.yml`); in any other format the
div is passed through as plain content with the `ppt-callout` class removed.

```markdown
::: {.ppt-callout
     x="62" y="35"
     dx="24" dy="14"
     x2="35" y2="72"}
The force is
$\mathbf{F}_{12}=-\mathbf{F}_{21}$.
:::
```

Attributes, all percentages of slide width or height:

| Attribute | Meaning | Default |
|:--|:--|:--|
| `x` | Horizontal center of the box | `50` |
| `y` | Vertical center of the box | `50` |
| `dx` | Box width | `20` |
| `dy` | Box height | `10` |
| `x2` | Horizontal endpoint of the leader line | `x` |
| `y2` | Vertical endpoint of the leader line | `y` |

`(x, y)` is the box center, `(dx, dy)` is the box size, and `(x2, y2)` is
where the leader line points. Non-numeric values fall back to their default
and emit a Quarto warning rather than aborting the render; a negative `dx`
or `dy` does the same (negative box dimensions are not clamped to zero,
since a zero-size box would be invisible and defeat the callout's purpose).

The leader line is drawn geometrically from `(x, y)` to `(x2, y2)` and then
painted *behind* the box, so the opaque box hides the segment nearest its
own center — the visible line appears to start at the box edge without any
line–rectangle intersection math.

### CSS custom properties

```scss
--ppt-callout-background: var(--ppt-surface);
--ppt-callout-color: var(--ppt-body-color);
--ppt-callout-border-color: var(--ppt-accent);
--ppt-callout-line-color: var(--ppt-accent);
--ppt-callout-border-width: 1px;
--ppt-callout-line-width: 2px;
--ppt-callout-radius: var(--ppt-radius);
--ppt-callout-font-size: 0.62em;
--ppt-callout-padding: 0.5em 0.65em;
```

The color-related defaults reference the theme's existing tokens, so a
project palette change in `custom.scss` (see Customization above) also
restyles callouts automatically, in both light and dark project palettes.
Override any of these globally in `custom.scss`, or scope them to one
callout with a `style` attribute on the div, the same pattern used by
`.layout-background-message`:

```markdown
::: {.ppt-callout x="50" y="50" dx="30" dy="16" x2="50" y2="50"
     style="--ppt-callout-background: #fff4e5; --ppt-callout-border-color: #d97706;"}
A warning-styled callout.
:::
```

### Fragments

Add `.fragment` (and any other Reveal.js fragment class, plus
`data-fragment-index`) to reveal the line, box, and text together as one
fragment step:

```markdown
::: {.ppt-callout .fragment
     x="65" y="35"
     dx="25" dy="12"
     x2="40" y2="65"}
Appears on click.
:::
```

Internally the filter moves fragment-related classes and
`data-fragment-index` to a positioning wrapper around the callout so the
whole thing animates as a unit; the div's identifier and any other
attributes (styles, `aria-*`, etc.) stay on the visible box.

### Element-relative anchors

Picking `x2`/`y2` by hand means re-measuring and re-editing them every time
the slide's content shifts. As an alternative, point the leader line at an
existing element instead of a fixed coordinate: mark the target with
`data-ppt-anchor="name"` (any span, div, image, etc.), then reference it
from the callout with `target="name"` instead of `x2`/`y2`:

```markdown
The force is [$\mathbf{F}_{12}$]{data-ppt-anchor="force-vector"} acting
along the bond axis.

::: {.ppt-callout x="70" y="25" dx="24" dy="12" target="force-vector"}
Force vector
:::
```

`ppt-callout.lua` cannot resolve this itself — Pandoc has no idea where
`force-vector` will actually land on the rendered page, since that depends
on fonts, line-wrapping, and image sizes. Instead the filter emits
`data-ppt-target="name"` on the callout and pulls in a small runtime script,
`ppt-callout.js` (only when at least one callout in the document uses
`target`), which:

- runs whenever a slide becomes current, on fragment reveal, and on resize;
- finds the `data-ppt-anchor` element within the *same slide*
  (`<section>`) as the callout;
- measures its center with `getBoundingClientRect()`, expresses that as a
  percentage of the slide section's own rect (which stays correct through
  Reveal's scaling transform, since both rects scale together), and sets
  the leader line's `x2`/`y2` directly.

The anchor name is an opaque string — it doesn't need to match any other
attribute. `target` and `x2`/`y2` can be combined: if both are given, the
numeric `x2`/`y2` are the leader line's position until the script measures
the real target (otherwise it defaults to the box center, i.e. invisible,
until resolved). If no element with a matching `data-ppt-anchor` exists on
the slide, the script logs a console warning and leaves the fallback
position in place — this can only be checked at runtime in the browser, not
at render time.

#### Positioning the box relative to the anchor

By default `target` only drives the leader line's far endpoint; the box
still sits at the fixed `(x, y)` you gave it (or the `50, 50` default). Add
`relx`/`rely` to position the box itself relative to the same resolved
anchor instead — once the script measures the target, the box's center
becomes `anchor + (relx, rely)`, and the line's start point moves with it
so it still originates at the box's own center:

```markdown
The force is [$\mathbf{F}_{12}$]{data-ppt-anchor="force-vector"}.

::: {.ppt-callout dx="24" dy="12" target="force-vector" relx="15" rely="-18"}
Force vector
:::
```

`relx`/`rely` require `target` — there's no anchor to be relative to
otherwise. If given without `target`, the filter emits a warning at render
time and falls back to `x`/`y` (default `50`/`50`) unchanged. Either can be
omitted; the missing one defaults to `0`, so `relx="15"` alone shifts the
box only horizontally, keeping it vertically level with the anchor. Until
the script resolves the target, the box still renders at its `x`/`y`
fallback (as usual for `target`), then jumps to the anchor-relative
position — the same one-frame fallback-to-resolved transition described
above.

### Limitations

- Reveal.js output only.
- The leader line always originates at the box center; there is no
  line–rectangle intersection calculation, so an unusually large or
  off-center box can visibly clip more (or less) of the line than a precise
  edge intersection would.
- No arrowheads, curved connectors, collision detection, or automatic
  routing.
- The box's size (`dx`/`dy`) is always explicit numbers; only its position
  can be anchored (via `target` + `relx`/`rely`), not its size.
- `target` (and `relx`/`rely`) require JavaScript and only resolve once the
  slide has been laid out in the browser, so they have no effect on non-JS
  export paths, and the very first paint may briefly show the fallback
  position.
- Box content that overflows its `(dx, dy)` box scrolls (`overflow: auto`)
  rather than growing the box.
- The decorative leader line is `aria-hidden`; only the box text is exposed
  to assistive technology.

## Utilities

- `.compact`: tighter paragraphs, lists, and code.
- `.small`, `.large`: local type-size adjustments.
- `.align-top`, `.align-center`, `.align-bottom`: vertical alignment inside grid/flex regions.
- `.full-height`: consume the available parent height.
- `.fit-image`: contain an image without cropping.
- `.cover-image`: fill a region and crop as needed.
- `.focus-left`, `.focus-right`: shift the crop of a `.cover-image`. For other positions, set `--ppt-cover-position`, for example `style="--ppt-cover-position: 20% 50%;"`.
- `.debug-layout`: outline the slide, title, and main content region.
- `.no-title`: remove the title and give its height to the main layout.
- `.no-footer`: hide both the footer and Reveal slide number on one slide.

To outline every slide temporarily, add the class `debug-layout` to the Reveal root with browser developer tools. For a single slide, add `{.debug-layout}` to its heading.

## Footer

Set a global footer in project or document YAML and let Reveal own the slide number:

```yaml
format:
  ppt-revealjs:
    footer: "Presentation title · Author"
    slide-number: true
```

This avoids duplicating the number in the footer. Set `footer: false` globally, or add `.no-footer` to an individual slide.

## Development workflow

1. Make a localized change in either `theme.scss` or `layouts.scss`.
2. Add or update the smallest representative slide in `template.qmd`.
3. Run `quarto preview template.qmd` from the repository root, or `quarto render` to also render the example styles.
4. Inspect normal view and PDF/export view at 1600 × 900.
5. Check titles, content bounds, images, equations, code, tables, fragments, notes, and footer behavior.
6. Increase `version` in `_extension.yml` when publishing a change.

Avoid global overflow hiding. If content exceeds its region, shorten it, use `.compact` or `.small`, or create a more suitable layout.

## License

[MIT](LICENSE)
