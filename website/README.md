# Website

The website of Ulido, <https://ulido.org>. Plain HTML, CSS and JavaScript, there is no build step.

To see it on your computer, start a local server from this folder:

```sh
cd public
python3 -m http.server
```

Then open <http://localhost:8000>.

Nothing is duplicated from the other parts of the repository, to never be outdated:

- The screenshots, the icons and the license of the font are symbolic links to the files of [`docs/`](../docs/) and [`app/`](../app/).
- [`logo.svg`](public/logo.svg) and [`social.png`](public/social.png) are drawn by [`generate_icons.dart`](../tools/generate_icons.dart), with all the other images of the logo.
- The fonts are the only exception, as the ones of the application are 20 times larger. To generate them again, for `Regular` ([`inter.woff2`](public/inter.woff2)) and `SemiBold` ([`inter-semibold.woff2`](public/inter-semibold.woff2)):

```sh
nix-shell -p 'python3.withPackages (p: [ p.fonttools p.brotli ])' --run "pyftsubset ../app/assets/fonts/inter/Inter-Regular.ttf --unicodes=U+0020-007E,U+00A0-00FF,U+2013-2014,U+2018-201D,U+2026 --layout-features=kern,liga,calt --flavor=woff2 --output-file=public/inter.woff2"
```

It is hosted on Cloudflare ([`wrangler.jsonc`](wrangler.jsonc)), deployed by [`website.yaml`](../.github/workflows/website.yaml).

The web app is not here but in [`app/`](../app/), it is hosted at <https://web.ulido.org>.
