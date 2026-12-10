## Backlog
- fixed: the site workflow failed on every main push since #1456 (10 Dec): docs/privacy.md gained the heat, heli and stall lines but site/public/privacy/index.html was not rebuilt, so the deploy stopped before Cloudflare. The page is rebuilt, and every pull request now runs `tools/site_build.py --check`, so an edit of docs/privacy.md or docs/support.md must ship its page in the same change.
- found: the Polish half of docs/privacy.md does not list the new events (heat level, heli flights, longest stalls, feedback's chip, quality and frame rate) that the English half now names.
