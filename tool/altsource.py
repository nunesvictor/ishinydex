#!/usr/bin/env python3
"""Monta a fonte (AltSource) do app nativo para o BariStore (#335).

O BariStore (e o AltStore e o SideStore) só oferece atualizações de um app
por uma fonte: um JSON com o app e as versões, a mais nova primeiro, cada
uma com o link do .ipa. O workflow do .ipa roda este script depois de
anexar o arquivo à release e publica o resultado no branch `altsource`,
servido em um endereço fixo:

    https://raw.githubusercontent.com/nunesvictor/ishinydex/altsource/altsource.json

Uso:
    tool/altsource.py --tag v2.33.6 --ipa ishinydex-v2.33.6-ios.ipa \\
        --url <link do .ipa na release> [--previous altsource.json] \\
        --out altsource.json
"""

from __future__ import annotations

import argparse
import datetime
import json
import re
from pathlib import Path

BUNDLE_ID = "dev.nunesvictor.ishinydex"
REPO = "https://github.com/nunesvictor/ishinydex"
# O ícone claro do binário (#471), não o escuro do Pages.
ICON = (
    "https://raw.githubusercontent.com/nunesvictor/ishinydex-frontend/main/"
    "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png"
)
# O IPHONEOS_DEPLOYMENT_TARGET do frontend.
MIN_OS = "15.0"
# A cor primária do tema do app.
TINT = "#C62828"
# Quantas versões a fonte guarda (o BariStore lê só a primeira).
KEEP = 10


def version_entry(tag: str, ipa: Path, url: str, date: str) -> dict:
    """A versão desta release, como o AltSource a descreve. O número é o
    CFBundleShortVersionString do app (a tag sem o "v"), o que o BariStore
    compara com o instalado."""
    return {
        "version": tag.removeprefix("v"),
        "date": date,
        "localizedDescription": f"Notas da versão: {REPO}/releases/tag/{tag}",
        "downloadURL": url,
        "size": ipa.stat().st_size,
        "minOSVersion": MIN_OS,
    }


def order(version: str) -> tuple:
    """Para ordenar as versões: "2.10.0" depois de "2.9.0", e a final depois
    das pré-releases dela ("2.0.0-beta.1" antes de "2.0.0")."""
    m = re.fullmatch(r"(\d+)\.(\d+)\.(\d+)(?:-(.+))?", version)
    if not m:
        return ((0, 0, 0), False, "")
    return (tuple(int(x) for x in m.groups()[:3]), m[4] is None, m[4] or "")


def build(new: dict, previous: dict | None) -> dict:
    """A fonte com [new] e as versões anteriores, sem repetir, da mais nova
    para a mais velha: gerar de novo o .ipa de uma tag antiga (à mão) não a
    põe na frente."""
    old: list[dict] = []
    for app in (previous or {}).get("apps", []):
        if app.get("bundleIdentifier") == BUNDLE_ID:
            old = app.get("versions", [])
    versions = [new] + [v for v in old if v.get("version") != new["version"]]
    versions.sort(key=lambda v: order(v.get("version", "")), reverse=True)
    return {
        "name": "iShinyDex",
        "identifier": f"{BUNDLE_ID}.source",
        "subtitle": "O app do iShinyDex para instalar por sideload.",
        "iconURL": ICON,
        "website": REPO,
        "tintColor": TINT,
        "apps": [
            {
                "name": "iShinyDex",
                "bundleIdentifier": BUNDLE_ID,
                "developerName": "Victor Nunes",
                "subtitle": "PersonalDex e caçadas de shiny.",
                "localizedDescription": (
                    "Controle da PersonalDex e das caçadas de shiny, com os "
                    "dados no aparelho e sync opcional pelo Dropbox."
                ),
                "iconURL": ICON,
                "tintColor": TINT,
                "category": "utilities",
                "screenshots": [],
                "versions": versions[:KEEP],
                "appPermissions": {"entitlements": [], "privacy": {}},
            }
        ],
        "news": [],
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--tag", required=True, help="a tag da release (v2.33.6)")
    parser.add_argument("--ipa", required=True, type=Path, help="o .ipa gerado")
    parser.add_argument("--url", required=True, help="o link do .ipa na release")
    parser.add_argument("--previous", type=Path, help="a fonte publicada antes")
    parser.add_argument("--out", required=True, type=Path)
    parser.add_argument(
        "--date",
        default=datetime.datetime.now(datetime.timezone.utc).strftime(
            "%Y-%m-%dT%H:%M:%SZ"
        ),
    )
    args = parser.parse_args()
    previous = None
    if args.previous and args.previous.exists():
        previous = json.loads(args.previous.read_text())
    source = build(version_entry(args.tag, args.ipa, args.url, args.date), previous)
    args.out.write_text(json.dumps(source, ensure_ascii=False, indent=2) + "\n")
    print(f"{args.out}: {[v['version'] for v in source['apps'][0]['versions']]}")


if __name__ == "__main__":
    main()
