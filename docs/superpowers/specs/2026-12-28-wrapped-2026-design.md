# 2026 Wrapped

Status: approved 2026-12-28.

## Intent

A Spotify-style year in review for the project: "AI's year, where everyone told us the same octopus fact." It will be posted on X and LinkedIn, so most people will meet it as images in a feed, then on a phone.

## Goals

- A story page at `/2026/`, one slide per screen, the same for every visitor.
- 4 images for X and a PDF carousel for LinkedIn, exported from that same page.
- Every slide makes sense alone, with the site URL in small print, because images get reshared without the post.
- Numbers are frozen. The weekly bot never changes them.

## Non-goals

- No quiz, no per-visitor result, no per-model Wrapped.
- No new dependency and no server code. Cloudflare Pages serves static files.
- No reusable generator for 2027.
- No automated posting. Aviv posts.

It fails if a slide states something the data does not support, or if text is too small to read in a phone feed.

## Approaches

1. **Standalone page (chosen).** One HTML file with the numbers written in. Smallest change, never drifts, has its own link and preview image. A late correction is a manual edit.
2. **Generated page.** `build/render_site.ts` renders it from `data.json` weekly. Always matches the data, but needs a year-end cutoff and tests, and pays off only with a 2027 edition.
3. **Inside the homepage.** Most visible, but adds to a 4.8 MB page and shares the homepage's preview image.

Aviv chose 1, plus social images, because it will be shared on X and LinkedIn.

## Slides

Numbers are final, counted at commit `e46a4c9`.

| # | Slide | Content |
|---|---|---|
| 1 | Intro | 288 models, one question. Nearly half of 866 answers (402) came from the same ten topics |
| 2 | Fact of the year | Octopuses have three hearts: 98 answers, 55 models. About half introduced it as surprising or little known |
| 3 | The immortal jellyfish didn't survive 2026 | By release year, like the homepage heatmap: 47% of answers from models released in 2025 (14 of 30, 10 models), 6% from 2026's (47 of 827). Octopus leads 2026 with 14% |
| 4 | AI writing tics | "Delve" in 0 of 866 answers. Em dash in 63% |
| 5 | Odd ones out | Juice 1 returned a website all three times. Moondream 3.1: "The word 'believe' contains 7 letters." Gemini 3.1 Pro ran out of tokens at "We only use 10% of our" |
| 6 | Rare gems and finale | Three true facts, each told by one model (below). Share button, link to all answers |

Aviv asked for fewer slides than the first draft's 10. Intro and numbers merged, octopus and superfans merged, rare gems and finale merged, lab personalities cut.

After seeing the first version, Aviv asked for more substance: slides must state the fact, not only its count, and slide 3 must say jellyfish used to be the top topic.

Wording rules:

- Slide 2: 98 answers mention "three hearts"; 124 mention octopuses. Do not mix the two.
- Slide 3: compare models by release year. Never say models changed their minds.
- Slide 1: no lab count. Provider names have duplicates, and one model has none.
- Slide 5: do not say all models were capped at 500 tokens. Juice 1 used up to 42,380.

### Rare gems

Each appears in one answer out of 866 and was checked against a source.

- **Boquila trifoliolata**, a vine that copies the leaves of the plant it climbs (Z.ai GLM 5 Turbo). [Nature](https://www.nature.com/articles/509010c)
- **Tibetans owe part of their altitude tolerance to an extinct human species** (Ling 3.1 Flash). [Nature](https://www.nature.com/articles/nature13408)
- **Pennsylvania's highest point is lower than Colorado's lowest** (Jev Router). [USGS](https://pubs.usgs.gov/gip/Elevations-Distances/elvadist.html)

Rejected: the Pringles can burial (13 answers), natural reactors at Oklo (22), human glow (23), and the kneecap and Andes claims, which look wrong.

## Page

- `site/2026/index.html`: self-contained, inline CSS, a few lines of inline JS.
- Native CSS scroll-snap with a progress bar. Swipe, wheel and keyboard all work.
- On slide 6 the share button and link stay visible without scrolling on a phone.
- The site's dark and gold palette with Fraunces and DM Mono. Dark only, so exports look the same everywhere.
- All content is visible without JS and without waiting for an animation. Respects `prefers-reduced-motion`.
- Share button uses `navigator.share`, falling back to copying the link.

## Site hooks

- Homepage link: `site/index.template.html`. `site/index.html` is generated.
- Sitemap entry: `buildSitemap()` in `build/render_site.ts`, with one assertion in `build/render_site.test.ts`.
- Preview image: `site/2026/og.png`, 1200×630, with matching Open Graph and Twitter tags.
- Then run `npm run build-site` and `npm test`.

## Social images

Saved in `social/2026/`, outside `site/`, so they are not deployed. Exported with the installed Chrome.

- **LinkedIn:** `linkedin.pdf`, 6 pages at 4:5, one slide per page, with backgrounds printed.
- **X:** 4 PNGs, 1080×1080: fact of the year, fall of the jellyfish, writing tics, odd ones out. Key content stays in the middle 16:9 band. Guides disagree on whether X crops four-image posts to squares or wide tiles, and this survives both.
- Render at a phone-size viewport and scale up, so text stays large. Wait for fonts. Check the size of every output and look at every image.
- `posts.md`: post text for both networks and alt text for the X images.

## Freeze

Use the December 28 bot update if it is merged before the build, otherwise current `main`. Recount every number and rare gem, and record the commit hash in a comment in the page.

## Launch order

1. Merge and let Cloudflare deploy.
2. Open the live page on a phone and check the preview card. Networks may cache a bad first preview.
3. Post on LinkedIn and X.

## Left to the builder

Slide typography and illustration, transitions, and the exact export commands.
