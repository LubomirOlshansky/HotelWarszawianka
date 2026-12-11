## Backlog
- fixed: the site workflow failed on every main push since #1456 (10 Dec): docs/privacy.md gained the heat, heli and stall lines but site/public/privacy/index.html was not rebuilt, so the deploy stopped before Cloudflare. The page is rebuilt, and every pull request now runs `tools/site_build.py --check`, so an edit of docs/privacy.md or docs/support.md must ship its page in the same change.
- fixed: the Polish privacy policy now lists the same play statistics as the English one (longest stalls, phone heat, heli flights, drive time between jobs); policy dated 10 December 2026.
