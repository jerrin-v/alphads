# Alpha Design System — Website (password-protected)

Website: **https://jerrin-v.github.io/alphads/** — the password-protected GitHub edition of the Alpha Design System documentation site ([design-system.alphaxdev.online](https://design-system.alphaxdev.online)), designed by Jerrin Varghese, UX UI Design Department, Alpha X.

## Current version

<!-- VERSION:START -->
| Site version | Build SHA | Built (UAE time) | DS version | GitLab commit | Published here (UAE time) |
|---|---|---|---|---|---|
| **2.0.0** | `1fe69dfe` | 10 Dec 2026, 10:29 | 1.59.04 | `bb9a6ff` | Fri 20 Nov 2026, 17:42:23 |
<!-- VERSION:END -->

The site version and Build SHA (a fingerprint of the built site) in the sealed backup, when it was built, the Alpha DS release it shows, the GitLab commit it came from, and when this GitHub copy was last published. The site version also shows on the sign-in page footer.

## Last 3 pushes

<!-- PUSH-LOG:START -->
| # | Pushed (UAE time, UTC+4) | Site version | Build SHA | Commit | What changed | Site |
|---|---|---|---|---|---|---|
| 1 | Thu 10 Dec 2026, 11:02:12 | 2.0.0 | `1fe69dfe` | [`946fac2`](https://github.com/jerrin-v/alphads/commit/946fac26e99229c1fab7425f4e0c297237521a84) | Site v2.0.0 (build 1fe69dfe) backup from GitLab bb9a6ff · DS v1.59.04 | ⏳ Publishing |
| 2 | Thu 10 Dec 2026, 11:01:19 | — | — | [`0c96e12`](https://github.com/jerrin-v/alphads/commit/0c96e1200cfb964c1e05baf5a5c14201a1b70bae) | Show the site version and Build SHA in the README | No site change |
| 3 | Thu 10 Dec 2026, 10:24:23 | — | — | [`5a12e64`](https://github.com/jerrin-v/alphads/commit/5a12e64b69d0b04f965302226548fa52f7d53eb1) | Show the site version and times in the README | No site change |
<!-- PUSH-LOG:END -->

Both tables update automatically after every push and every site publish (workflow **Update push log**).

## What's in this repo

- `backup/alpha-ds-site.tar.gz.age` — every file of the site (pages, data, images, plugin screens, fonts, server and CI files), sealed with [age](https://age-encryption.org).
- `backup/BUILD.txt` — which Alpha DS release and GitLab commit the sealed backup holds, and when it was packed.
- `keys/backup-recipient.txt` — the public key the backup is sealed to. It can't open anything.
- `tools/` and `.github/workflows/publish.yml` — the sign-in page script and the publishing workflow.
- The working source lives on the Alpha X GitLab (`design-system/design-system`). Every site release there is mirrored here as a new sealed backup.
- `.github/workflows/push-log.yml` — keeps the **Current version** and **Last 3 pushes** tables above up to date.

**If the GitLab repository is ever lost, see [RESTORE.md](RESTORE.md)**: open the sealed backup to get the complete GitLab repository at the commit named in `BUILD.txt`.

---

© 2026 Alpha X · Designed by Jerrin Varghese. All rights reserved — see [LICENSE](LICENSE).
