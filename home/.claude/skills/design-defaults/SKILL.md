---
name: design-defaults
description: Process for designing and building web UI so it fits the product instead of falling back to generic AI-looking defaults. Use when building, redesigning or restyling a web page, site, app screen, component, landing page, dashboard or HTML artifact. Not for backend-only changes or small fixes that don't change how something looks.
---

# Design defaults

Without direction, a model picks the most probable design, and every
generation of "probable" becomes recognisable as AI-made. The fix is not a
different trendy style; it is decisions made for this specific product,
chosen by the user, then held consistent.

If the project has a `DESIGN.md`, tokens or a theme, follow it. It overrides
everything below except the review step. Skip steps 2 and 3 when the
direction is already set.

## 1. Understand the product first

- State the product's subject, its audience, and the primary task of each
  screen you will build. If the brief doesn't say, ask before designing.
- Draw visual ideas from the subject's own world: its industry, materials,
  tools and vocabulary.
- Use real content, including long and short strings, not lorem ipsum or
  slogans. If you lack content, ask or write plausible, specific copy.

## 2. Propose directions and let the user pick

Propose 4 distinct visual directions tailored to this brief, each as:
background hex / accent hex / typeface, plus a one-line rationale tied to
the subject. Make them differ from each other, not four variations of one
idea. Wait for the user to pick (or mix) before building.

## 3. Write the plan, then check it

Before code, write a short plan:

- 4–6 named colour tokens with hex values and their roles.
- Typefaces and a type scale with roles (display, body, UI, data).
- Spacing scale, radius and motion rules.
- Layout of each screen as an ASCII wireframe.
- 2–3 design principles for this product.

Then reread it. Revise any part that you would produce for any similar
page, and say what you changed. If the project has no `DESIGN.md`, offer to
save the plan as one.

## 4. Avoid autopilot defaults

Unless the brief or `DESIGN.md` asks for them, don't use:

- A cream or off-white background, a serif display headline with an italic
  or coloured accent word, or a terracotta, clay, olive or forest accent.
- Purple, indigo or violet gradients, gradient text, or Inter as the only
  typeface.
- A near-black page with one neon accent, or a broadsheet layout with
  hairline rules, as a default rather than a choice.
- ALL-CAPS tracked eyebrow labels, 01/02/03 labels on things that aren't a
  sequence, monospace meta labels, "A · B · C" meta strings, or "→" on
  buttons.
- Pill buttons and pill badges by default; identical rounded cards with one
  soft shadow; an icon tile above every heading; cards nested in cards;
  emoji as icons; glassmorphism.
- Fade-and-slide-up on every section, or a hover lift on every card.
- Slogan copy ("Build faster. Ship smarter."), vague CTAs ("Get started",
  "Submit") where a specific verb fits, or invented stats and testimonials.

Banning these is not the goal; replacing them with a choice you can justify
for this product is. Don't swap in another stock style (brutalism, grain,
hand-drawn) unless the product calls for it.

## 5. Build to a quality floor

- Use the plan's tokens; no one-off colours, sizes or radii.
- Design empty, loading and error states, not only the happy path.
- Visible keyboard focus, sufficient contrast, semantic HTML, labelled
  inputs, and `prefers-reduced-motion` respected.
- Works at mobile width with no horizontal scroll.
- Button labels say what happens ("Save changes"); success messages match
  them ("Saved"); errors say what went wrong and what to do.

## 6. Review before calling it done

- Run the page and have the `design-review` agent review it at its URL. Fix
  Blockers and High issues, then review again if the changes were large.
- Add any autopilot pattern the review or the user spots to the project's
  ban list (in `DESIGN.md`, or the project's `CLAUDE.md`), so it doesn't
  come back.
