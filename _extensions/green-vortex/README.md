# Green Vortex

Off-white paper for teaching slides, and a spiral of nested green polygons
(each one inscribed in the one before it) behind the title and section slides.
Headings and text are set in Figtree, code in JetBrains Mono.

## Use it

```bash
quarto add jansim/quarto-revealjs-themes
```

then set the format in your document's front matter:

```yaml
format:
  green-vortex-revealjs:
    footer: "Your talk"
    logo: images/logo.png   # top left of the title slide only, on a white tile
    vortex: square          # shape behind the title slide
```

The [example deck](https://jansim.github.io/quarto-revealjs-themes/examples/green-vortex/)
([source](../../examples/green-vortex/index.qmd)) shows everything below in use.

Everything is plain Quarto: there are no custom classes to learn. The theme works
at Quarto's default 1050 × 700 and at 16:9 (`width: 1280`, `height: 720`).

## A moving vortex

[Greenhue Vortex](https://simson.io/tools/media/greenhue-vortex/) renders the
same spiral of nested green polygons as a seamless MP4 loop, twisting or zooming
in endlessly. Use it as a moving background, e.g. for a section slide (give it
a dark `background-color` so the text turns white):

```markdown
# Section {background-video="vortex.mp4" background-video-loop="true" background-color="#002813"}
```

## What it adds

| Markdown | Result |
|----------|--------|
| `subtitle:` | Shown as a small mint label above the title |
| `vortex: square` | Shape behind the title slide: `triangle`, `square`, `pentagon`, `hexagon` or `octagon` |
| `# Section` | Section slide on the vortex; the shapes take turns from one section to the next |
| `# Section {vortex="hexagon"}` | Pick the shape for one section |
| `## Title {background-color="black"}` | White on black, e.g. for practicals |
| `## End {.center background-color="black"}` | A large mint heading, for wrap-ups |
| `## Title {background-image="photo.jpg" background-color="black" background-opacity="0.5"}` | Dark photo: white text with a soft shadow |
| `## Title {background-image="photo.jpg"}` | Light photo: dark text with a soft white glow |

reveal.js only knows a slide is dark from its `background-color`, so give dark
photos and videos one. Any background you set yourself on a `#` heading replaces
the vortex.

The sample deck's `[text]{.alert}`, `[text]{.highlight}` and `[text]{.sticker}`
are styled too.
