# Privacy

Green Claude collects no data. The plugin has no telemetry, no account and no server of its own.

- **Skill and rules**: text files that Claude Code loads into the session. Your code reaches Claude the same way it does in any Claude Code session, under Anthropic's terms.
- **Audit scripts** (`eco-audit.sh`, `eco-score.sh`): Bash, awk and jq that run on your machine. They make no network call and send nothing anywhere.
- **Live page check** (`eco-live.sh`): the only script that uses the network. It runs when you or Claude give it a URL, and requests that page plus its CSS and JS on the same host, and the headers of its images on the same host. It sends nothing else and contacts no other host unless the page redirects.
- **Conformity certificate** (`eco-conformite.sh`): runs on your machine with no network call. The certificate it writes names the repository, the `origin` URL without credentials, query or fragment (it leaves out local paths), the commit hash, and file paths with line numbers. Your team decides whether to share it.
- **Hooks**: they run the audit locally. The `[cache]` hook stores replies in `~/.cache/green-claude` (or `GREEN_CLAUDE_CACHE_DIR`) on your machine and deletes them after one hour.
- **Website** (institut-du-numerique-responsable.github.io/green-claude): self-hosted Matomo audience measurement, with cookies disabled and no third-party tracker. The plugin itself never contacts this site.

Questions: open an issue on [GitHub](https://github.com/Institut-du-Numerique-Responsable/green-claude/issues) or see [SUPPORT.md](SUPPORT.md).

## Confidentialité

Green Claude ne collecte aucune donnée. Le plugin n'a ni télémétrie, ni compte, ni serveur. Les scripts d'audit tournent sur votre machine sans appel réseau. Seul `eco-live.sh` utilise le réseau : il demande la page dont vous donnez l'adresse, ses CSS et ses JS du même domaine, les en-têtes de ses images du même domaine, et suit les redirections. Le cache `[cache]` reste dans `~/.cache/green-claude`, purgé après une heure. `eco-conformite.sh` tourne aussi en local, sans appel réseau ; le certificat qu'il écrit contient le nom du dépôt, l'URL `origin` sans identifiants, requête ni fragment (il omet les chemins locaux), le hash du commit et des chemins de fichiers avec numéros de ligne. Le site de présentation mesure son audience avec un Matomo auto-hébergé, sans cookie ni traceur tiers.
