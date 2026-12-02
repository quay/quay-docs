#!/usr/bin/env python3
"""Rewrite JTBD/job-id and bare-host links for book-centric MkDocs nav.

Run against content/ after migrate-asciidoc (and after book-centric nav.yml).
Safe to re-run.
"""
import os
import sys
from pathlib import Path

ROOT = Path(
    os.environ.get("CONTENT_ROOT")
    or (sys.argv[1] if len(sys.argv) > 1 else Path(__file__).resolve().parent / "content")
).resolve()

GLOBAL = [
    ("(#issue-expiring-robot-api-tokens)", "(#robot-api-tokens-overview)"),
    (
        "(#manage-oauth-access-tokens-for-the-red-hat-quay-api)",
        "(#oauth2-access-tokens)",
    ),
    (
        "(#install-red-hat-quay-on-openshift-container-platform)",
        "(#operator-install)",
    ),
    (
        "(#authenticate-users-with-ldap)",
        "(#ldap-authentication-setup-for-quay-enterprise)",
    ),
    ("(#reclaim-storage-with-garbage-collection)", "(#garbage-collection)"),
    (
        "(#enable-read-only-mode-for-red-hat-quay-on-openshift)",
        "(#optional-enabling-read-only-mode-backup-restore-ocp)",
    ),
    (
        "(#configure-ssl-tls-for-quay-on-openshift)",
        "(#operator-custom-ssl-certs-config-bundle)",
    ),
    (
        "(#organize-users-into-teams-for-shared-access-control)",
        "(#teams-overview)",
    ),
    (
        "(#set-tag-expiration-and-retire-tags)",
        "(#setting-tag-expirations-v2-ui)",
    ),
    ("(/clair/modules/clair-updater-urls#clair-updater-urls)", "(#clair-updater-urls)"),
    ("](quay.io)", "](https://quay.io)"),
    ("](registry.redhat.io)", "](https://registry.redhat.io)"),
    ("(#red-hat-quay-release-notes)", "(../release_notes/master.md#quay-release-notes)"),
    (
        "(#understand-red-hat-quay-capabilities-and-architecture)",
        "(../architecture/master.md#quay-architecture)",
    ),
]

MODIFY = "(#modify-red-hat-quay-configuration-on-openshift-container-platform)"
MODIFY_SAME = "(#modifying-quayregistry-cr-after-deployment)"
MODIFY_CROSS = "(../config_quay/master.md#modifying-quayregistry-cr-after-deployment)"


def main() -> None:
    changed = []
    for path in ROOT.rglob("*.md"):
        text = path.read_text()
        orig = text
        for old, new in GLOBAL:
            text = text.replace(old, new)
        if MODIFY in text:
            if "config_quay" in path.parts or path.name == "config-preconfigure-automation-intro.md":
                text = text.replace(MODIFY, MODIFY_SAME)
            else:
                text = text.replace(MODIFY, MODIFY_CROSS)
        if text != orig:
            path.write_text(text)
            changed.append(path)
    print(f"Updated {len(changed)} files")


if __name__ == "__main__":
    main()
