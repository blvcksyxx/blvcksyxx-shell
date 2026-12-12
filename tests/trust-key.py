#!/usr/bin/env python3
from pathlib import Path
import subprocess
import tempfile


root = Path(__file__).resolve().parents[1]
tool = root / "bin/rice-trust-key"


def run(args, **kwargs):
    return subprocess.run(args, text=True, capture_output=True, **kwargs)


with tempfile.TemporaryDirectory(prefix="rice-trust-key-") as temporary:
    temp = Path(temporary)
    repo = temp / "repo"
    (repo / "install").mkdir(parents=True)
    run(["git", "init", "--quiet", str(repo)], check=True)
    run(["git", "-C", str(repo), "remote", "add", "origin", "https://github.com/blvcksyxx/blvcksyxx-shell.git"], check=True)
    signers = repo / "install/trusted-signers"
    original = "blvcksyxx-release ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEY8jwaxn6PO0UplxdZHUvBztMCu7AyVoHV6nrEwl2Km old-key\n"
    signers.write_text(original)
    signers.chmod(0o640)

    private = temp / "rotation-key"
    generated = run(["ssh-keygen", "-q", "-t", "ed25519", "-N", "", "-f", str(private)])
    assert generated.returncode == 0, generated.stderr
    public = Path(str(private) + ".pub")
    fingerprint = run(["ssh-keygen", "-lf", str(public), "-E", "sha256"], check=True).stdout.split()[1]

    failed = run([str(tool), "--repo", str(repo), "--public-key", str(public), "--fingerprint", "SHA256:wrong"])
    assert failed.returncode != 0 and signers.read_text() == original
    print("ok - key rotation rejects an unverified fingerprint")

    added = run([str(tool), "--repo", str(repo), "--public-key", str(public), "--fingerprint", fingerprint])
    assert added.returncode == 0, added.stderr
    lines = signers.read_text().splitlines()
    assert lines[0] == original.strip()
    assert lines[1].startswith("blvcksyxx-release ssh-ed25519 ")
    assert signers.stat().st_mode & 0o777 == 0o640
    assert list((repo / ".git").glob("trusted-signers.before-rotation-*"))
    print("ok - key rotation appends atomically and preserves permissions")

    duplicate = run([str(tool), "--repo", str(repo), "--public-key", str(public), "--fingerprint", fingerprint])
    assert duplicate.returncode == 0 and "already trusted" in duplicate.stdout
    assert len(signers.read_text().splitlines()) == 2
    print("ok - key rotation is idempotent")

    for key, value in (("user.name", "release-test"), ("user.email", "release-test@example.org"),
                       ("gpg.format", "ssh"), ("user.signingkey", str(private))):
        run(["git", "-C", str(repo), "config", key, value], check=True)
    run(["git", "-C", str(repo), "-c", f"gpg.ssh.allowedSignersFile={signers}",
         "commit", "--allow-empty", "-S", "-m", "migration-test"], check=True)
    run(["git", "-C", str(repo), "-c", f"gpg.ssh.allowedSignersFile={signers}", "verify-commit", "HEAD"], check=True)
    print("ok - migrated trust verifies a signed commit")

    run(["git", "-C", str(repo), "remote", "set-url", "origin", "https://example.invalid/blvcksyxx/blvcksyxx-shell.git"], check=True)
    rejected = run([str(tool), "--repo", str(repo), "--public-key", str(public), "--fingerprint", fingerprint])
    assert rejected.returncode != 0 and len(signers.read_text().splitlines()) == 2
    print("ok - key rotation rejects a foreign repository")
