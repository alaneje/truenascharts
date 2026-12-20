import pathlib

# Apps to update. Start with a single example (community/jellyfin).
APPS = [
    {
        "name": "jellyfin",
        "train": "community",
        "check_ver": {
            "type": "dockerhub",
            "package_owner": "jellyfin",
            "package_name": "jellyfin",
            # Use Docker Hub "latest" as the anchor, but write back a stable tag.
            "anchor_tag": "latest",
            # Prefer the multi-arch timestamp tag (e.g. 2025121505).
            # Fallbacks:
            # - semver (e.g. 10.10.6)
            # - arch-specific timestamp tag if multi-arch doesn't exist (e.g. 2025121505-amd64)
            "version_matcher": [r"^\d{10}$", r"^\d+\.\d+\.\d+$", r"^\d{10}-amd64$"],
        },
    },
    {
        "name": "adguard-home",
        "train": "community",
        "check_ver": {
            "type": "dockerhub",
            "package_owner": "adguard",
            "package_name": "adguardhome",
            # Use Docker Hub "latest" as the anchor, then pick the best stable tag for that digest.
            "anchor_tag": "latest",
            # Prefer v-prefixed semver tags (e.g. v0.107.71). Chart appVersion will be derived as 0.107.71.
            "version_matcher": [r"^v\d+\.\d+\.\d+$", r"^\d+\.\d+\.\d+$"],
        },
    },
    {
        "name": "pihole",
        "train": "charts",
        "check_ver": {
            "type": "dockerhub",
            "package_owner": "pihole",
            "package_name": "pihole",
            "anchor_tag": "latest",
            "version_matcher": [r"^\d+\.\d+\.\d+$"],
        },
    },
    {
        "name": "pottytracker",
        "train": "charts",
        "check_ver": {
            "type": "ghcr",
            "package_owner": "alaneje",
            "package_name": "pottytracker",
            "anchor_tag": "latest",
            "version_matcher": [r"^sha-[0-9a-f]{7,}$"],
        },
    },
    {
        "name": "faceytalk",
        "train": "charts",
        "check_ver": {
            "type": "ghcr",
            "package_owner": "alaneje",
            "package_name": "faceytalk-server",
            "anchor_tag": "latest",
            "version_matcher": [r"^sha-[0-9a-f]{7,}$"],
        },
    },
    {
        "name": "accountable",
        "train": "charts",
        "check_ver": {
            "type": "ghcr",
            "package_owner": "alaneje",
            "package_name": "accountable",
            "anchor_tag": "latest",
            "version_matcher": [r"^sha-[0-9a-f]{7,}$"],
        },
    },
    {
        "name": "pgweb",
        "train": "community",
        "check_ver": {
            "type": "dockerhub",
            "package_owner": "sosedoff",
            "package_name": "pgweb",
            "anchor_tag": "latest",
            "version_matcher": [r"^\d+\.\d+\.\d+$", r"^v\d+\.\d+\.\d+$"],
        },
    },
    {
        "name": "shoutrrr",
        "train": "community",
        "check_ver": {
            "type": "ghcr",
            "package_owner": "coollabsio",
            "package_name": "shoutrrr",
            "anchor_tag": "latest",
        },
    },
    {
        "name": "frappe-hrms",
        "train": "community",
        "check_ver": {
            "type": "dockerhub",
            "package_owner": "miketkb910",
            "package_name": "frappe-hrms",
            "anchor_tag": "latest",
        },
    },
    {
        "name": "mariadb",
        "train": "community",
        "check_ver": {
            "type": "dockerhub",
            "package_owner": "library",
            "package_name": "mariadb",
            "anchor_tag": "latest",
        },
    },
    {
        "name": "horilla",
        "train": "community",
        "check_ver": {
            "type": "dockerhub",
            "package_owner": "horilla",
            "package_name": "horilla",
            "anchor_tag": "1.4",
        },
    },
    {
        "name": "immich",
        "train": "community",
        "check_ver": {
            "type": "ghcr",
            "package_owner": "immich-app",
            "package_name": "immich-server",
            "anchor_tag": "release",
            "version_matcher": [r"^v\d+\.\d+\.\d+$"],
        },
    },
    {
        "name": "github-runner",
        "train": "community",
        "check_ver": {
            "type": "dockerhub",
            "package_owner": "myoung34",
            "package_name": "github-runner",
            "anchor_tag": "latest",
        },
    },
    {
        "name": "unity-accelerator",
        "train": "community",
        "check_ver": {
            "type": "dockerhub",
            "package_owner": "unitytechnologies",
            "package_name": "accelerator",
            "anchor_tag": "latest",
        },
    },
]

# Repo root (TrueNASCharts/)
CHARTS_DIR = pathlib.Path(__file__).resolve().parent.parent


