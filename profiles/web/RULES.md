# Web traps

**Four entries. That is honest rather than complete** — this profile is young, and a thin file that
names its gaps beats a padded one the next session will trust.

---

## A DOM assertion proves an attribute exists; only the render proves it did anything

A control can carry exactly the right markup and attributes and still paint into the wrong container
— behind another element, outside the scroll area, off screen. The failure shape is **true in source,
false on screen**, and nothing in the markup distinguishes the two.

**How to apply.** For anything positional, visible or layered, **assert on geometry**: bounding boxes,
computed visibility, stacking. Reserve attribute assertions for attributes. This is the single
highest-yield web assertion habit.

## The built artifact is not the source

The bundler can keep a previous entry chunk, so a driven round can test code that is not the code
under review.

**How to apply.** **Check the artifact's modification time and grep its bundle for the change you
expect** before you trust a browser reading. Clear the output directory before a re-gate.

## Untrusted text that is rendered as markup needs a proven sanitizer

Adding a sanitizer is the easy half. The half that matters is the **fixture** — without hostile
input, a sanitizer is an instrument nobody has seen fail.

**How to apply.** Sanitize at the render boundary, forbid images and link targets outright, and force
`rel="noopener noreferrer"` in a post-sanitize hook so an author-supplied value cannot survive. **Then
pin it with one document containing a script tag, an image with an error handler, and a `javascript:`
link**, and an arm asserting all three absent, no dialog raised and no console error.

## Persistent browser storage does not clear the way you expect

Data in origin-private storage survives a reload, and clearing site data by hand is not something a
user can be walked through reliably. An app that cannot start has no surface left to fix itself from.

**How to apply.** If the app stores anything locally that it cannot rebuild, **write the recovery path
before you need it** and put it in `STATE.md` — including which obvious attempts do *not* work. Then
make the app detect the unrecoverable state and offer the one action that does.

## The host can change what it serves after the build

Static hosts offer features that rewrite the deployed HTML at deploy time — a badge or feedback
drawer, analytics, snippet injection, asset optimisation. An origin census over the source and the
built artifact cannot see them, so a site that loads nothing from another origin in every test can
serve a third-party script live. Turning the feature off changes nothing until the next deploy.

**How to apply.** Turn every such feature off when the site is created and list them in the owner's
setup steps. **After each deploy, fetch the live pages and run the same origin check against what was
served**, not only against the artifact. After toggling a host setting, redeploy and check again.
