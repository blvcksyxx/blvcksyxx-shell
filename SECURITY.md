# Security

blvcksyxx shell is a desktop shell: the installer copies scripts into `~/.local/bin`, they run
at login, and a few steps ask for sudo (packages, the input group, SDDM). This file says what
is checked, what is a choice, and what it does not protect against.

## Supported versions

Security fixes go to the newest `3.x` release and to `main`. Older releases do not receive
separate fixes.

## Reporting a vulnerability

Please do not open a public issue for a security problem. Use GitHub's private vulnerability
reporting:

https://github.com/blvcksyxx/blvcksyxx-shell/security/advisories/new

Include the shell version (`cat ~/.config/rice/version`), your distribution, the steps to
reproduce it and what an attacker could do. Do not access other people's data, and do not
publish the details before a fix is available.

## Signed releases and updates

Release tags are signed with the project's SSH signing key. The trusted public keys are in
[`install/trusted-signers`](install/trusted-signers):

```
SHA256:n/ILvwETafTMBy9wi162zxGxu6TL8M9i+GJKC3zOd0o
SHA256:28IhTbMDor82LHj3vKSiMc3y7YQv7eJZN5XciUSAXwM
```

The second fingerprint is the replacement Ed25519 key prepared for this release. It is listed under both the
maintainer's commit email and the release principal so CI can verify commits and the release workflow can verify
tags and manifests. It becomes the release signer only after its public key is registered with GitHub and the
matching private key is saved as the repository Actions secret `RELEASE_SIGNING_KEY`. Until then the existing
signer remains active.

Every GitHub release also has these files:

- `blvcksyxx-shell-<version>.tar.gz` — the source archive
- `SHA256SUMS` — its SHA-256
- `SHA256SUMS.sig` — the SSH signature of `SHA256SUMS`
- `trusted-signers` — the public key used for that signature

Verify a downloaded release before running it:

```bash
ssh-keygen -Y verify -f trusted-signers -I blvcksyxx-release \
  -n blvcksyxx-release -s SHA256SUMS.sig < SHA256SUMS
sha256sum -c SHA256SUMS
```

`install.sh --update` fetches the update first, verifies that the exact commit is either a
signed `v*` tag or a signed commit from this key, and only then fast-forwards. If the
signature is missing or wrong, the update stops and nothing is changed. Local changes are
kept on a branch and in a stash when the history has to be reset. A checkout without a
signature can still be installed manually, but it is not an update path.

Check a clone with:

```bash
git -c gpg.ssh.allowedSignersFile=install/trusted-signers verify-tag v1.11
git -c gpg.ssh.allowedSignersFile=install/trusted-signers verify-commit HEAD
```

The private signing key is not in this repository. It is kept by the maintainer and in the
GitHub Actions secret used by `.github/workflows/release.yml`. A key rotation updates
`install/trusted-signers` and the release files.

### Rotate a release key when the previous private key is unavailable

There is no cryptographic way to prove a new key was authorized by an unavailable old private key. A manual
migration is therefore an explicit trust-on-first-use decision, not a continuation of the old signature chain. Do
not proceed unless the new SHA-256 fingerprint is independently confirmed as belonging to `blvcksyxx`.

The maintainer must publish the complete fingerprint on <https://shell.blvcksyxx.xyz/security> and register the
public key as a GitHub account **Signing Key**. Users must compare the fingerprint from the independently hosted
project site with the key GitHub reports as verified for a signed release tag. A key found only in a release archive
or repository is not independent confirmation. The project site must be updated before any user is asked to migrate.

After the maintainer has published the new key, an existing user can migrate without turning off verification:

1. Download the release archive, `SHA256SUMS`, and `SHA256SUMS.sig`. Obtain the `.pub` key and fingerprint through
   the two independently verified channels above.
2. Check the public key fingerprint and verify the manifest signature before trusting the archive:

   ```bash
   ssh-keygen -lf blvcksyxx-shell-release.pub -E sha256
   printf 'blvcksyxx-release %s\n' "$(cat blvcksyxx-shell-release.pub)" > allowed_signers
   ssh-keygen -Y verify -f allowed_signers -I blvcksyxx-release \
     -n blvcksyxx-release -s SHA256SUMS.sig < SHA256SUMS
   sha256sum -c SHA256SUMS
   ```

3. Extract the verified archive, then add the new key to the installed checkout. This writes atomically, keeps the
   old key, checks the exact HTTPS origin, and saves the prior trust file under `.git`:

   ```bash
   ./bin/rice-trust-key --public-key ./blvcksyxx-shell-release.pub \
     --fingerprint 'SHA256:...'
   ```

   The fingerprint argument must be the complete value independently checked in step 1. The command uses the
   checkout path in `~/.config/rice/repo`; `--repo PATH` can be used if that marker is absent.
4. Run `rice-update`. It verifies the signed target commit before changing the checkout. If the new repository has
   unrelated history, the update keeps the old state in a branch and stash before checking out the verified commit.
5. Check that the installed `install/trusted-signers` contains both the old and new keys. Never accept an unsigned
   commit, release, or update to make this migration work.

The release signing key is separate from HTTPS git authorization. Register its public key at
`https://github.com/settings/keys` as a **Signing Key**. Store the matching private key only in the repository's
Actions secret named `RELEASE_SIGNING_KEY`; do not put it in the repository, an issue, a chat, or a workflow log.
The release workflow checks that this key matches a public signer in `install/trusted-signers` and verifies its
generated signature before upload.

To configure the replacement key prepared for this release:

1. Download the provided private key through the protected workspace file link and store it on a trusted device
   with owner-only permissions. Do not send it through chat, add it to a repository, or include it in logs.
2. Open `https://github.com/settings/keys`, click **New SSH key**, set the title to
   `blvcksyxx shell release signing`, choose **Signing Key**, paste the supplied public key, and save. Confirm that
   GitHub shows fingerprint `SHA256:28IhTbMDor82LHj3vKSiMc3y7YQv7eJZN5XciUSAXwM`.
3. Open `https://github.com/blvcksyxx/blvcksyxx-shell/settings/secrets/actions`, click **New repository secret**,
   set the name to `RELEASE_SIGNING_KEY`, and paste the complete private-key file contents in the value field. Save.
   After the repository is recreated, repeat this step for the new repository because Actions secrets do not transfer.
4. The public key is already listed in `install/trusted-signers`. The release workflow checks that the configured
   secret derives that key and verifies the signed tag and release manifest before upload.

## What the code checks

- **Updates only come from this project.** The origin must be
  `github.com/<owner>/blvcksyxx-shell` (a fork is allowed, a remote edited into the repo is
  not), and the exact commit that is checked out must carry a valid signature from the
  release key.
- **A changed installer is not started on its own.** An update that brings a new `install.sh`
  or `install/lib` shows the diffstat and asks in a terminal before anything is pulled; an
  update started from Settings opens a terminal with `rice-update` for that question instead
  of going on. `RICE_TRUST_UPDATE=1` is the explicit opt-out.
- **Downloads are verified before use.** Every archive and file the installer downloads
  itself is pinned to a release tag and its SHA-256 is in `install/checksums.txt`
  (`install/lib/secure.sh`); a file with an unpinned name is not downloaded at all, and a
  hash mismatch is deleted and reported. The `rice-*` helpers use `bin/rice-download`, which
  accepts HTTPS only, requires an exact SHA-256, writes to a temporary file and replaces the
  destination only after the checksum matches. Mutable URLs such as `releases/latest` are not
  used.
- **Archives cannot write outside their folder.** `extract_verified` refuses absolute paths,
  `../` and links pointing out of the destination.
- **The input group is opt-in.** The push at the edge of Infinite Desktop (and its whole
  mouse on Hyprland 0.55) reads `/dev/input`, so it needs it, but that permission lets every
  program you run read every keyboard on the machine. On 0.56+ the mouse needs nothing.
  `./install.sh --input-group` (or Settings > Desktop > Infinite Desktop > Allow) enables it
  after saying so.

## What is a choice, not a default

All three are in Settings > Language & region > Online lookups.

- **Weather**: a place is required before any request (`rice-weather place "Warsaw"`);
  otherwise wttr.in would geolocate your IP. Until then the widgets show the cached answer
  or nothing. An install that already showed the weather keeps the place wttr.in had named.
  Requests use `https://wttr.in`.
- **Lyrics**: asking lrclib.net about the current song (artist and title) is off for new
  installs (`rice-lyrics on`). An install that already had lyrics keeps them on. Cached
  lyrics are used either way.
- **Update checks**: on by default, once a day (`every_minutes` in
  `~/.config/rice/update.json`), off with `rice-update watch off`.

## Downloaded files

This covers the fonts, cursor packs, Bibata cursor and matugen. Their pinned versions and
checksums are next to their URLs in `bin/rice-fonts`, `bin/rice-cursor` and `install.sh`.
Updating one means changing its URL and checksum together.

AUR packages are built by `paru`/`yay`, which run the checks in their `PKGBUILD`; they are
not downloaded by `rice-download`.

## Known limits

- **The signing key is the trust anchor.** The guards above stop a foreign remote, an
  unsigned commit and a silent installer swap, but whoever holds the signing key can still
  sign code. If that matters to you, run from your own fork and review what the update
  changes before answering "y".
- **`rice-security` integrity baseline is tamper-evident, not tamper-proof.** It is a hash
  list in your own `~/.config`, so it notices accidental or casual changes; a process
  running as you can rewrite it.
- **The AUR helper is built, not pinned.** When Arch has neither paru nor yay, the installer
  clones the helper's package from the AUR at its current HEAD and builds it. The hashes
  above cover the downloads the installer makes itself, not AUR packages.
- **Other downloads are data, not code.** `rice-cursor` pins its cursor packs and Bibata to
  exact releases or commits and checks their SHA-256; `rice-fonts` pins every font URL the
  same way. Both download through `rice-download`, and every archive they open is
  path-checked.
- **Local code is trusted.** The shell runs what is in `~/.config/quickshell` and
  `~/.config/hypr` at login. The checks above cover the path *into* your machine, not
  someone who can already write there.

## Checks

`tests/security.sh` runs on any machine (no Linux needed) and in CI on every push. CI also
runs ShellCheck, Python compilation, Qt 6 `qmllint`, a pinned-download guard and a signed
commit check.
