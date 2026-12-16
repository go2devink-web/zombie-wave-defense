#!/usr/bin/env python3
"""
Builds ZombieWaveDefense.rbxlx - a Roblox place file you can open in Studio.

The map, zombies, rifle, shop pads and HUD are all created at run time by the
scripts, so the place file only has to carry the two scripts. That keeps the
file small and means the same source works three ways: open the .rbxlx, sync
with Rojo, or paste the scripts into an existing place.
"""

from __future__ import annotations

import pathlib
import sys
from xml.dom import minidom

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "ZombieWaveDefense.rbxlx"

SOURCES = {
    "Game": ("Script", ROOT / "src/ServerScriptService/Game.server.luau"),
    "Client": ("LocalScript", ROOT / "src/StarterPlayer/StarterPlayerScripts/Client.client.luau"),
}

HEADER = (
    '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" '
    'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
    'xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">\n'
    "\t<External>null</External>\n"
    "\t<External>nil</External>\n"
)

COUNTER = [0]


def ref() -> str:
    COUNTER[0] += 1
    return f"RBX{COUNTER[0]:X}"


def source_of(name: str) -> str:
    _, path = SOURCES[name]
    if not path.exists():
        raise SystemExit(f"missing source: {path}")
    text = path.read_text(encoding="utf-8")
    if "]]>" in text:
        raise SystemExit(f"{path.name} contains ']]>' which breaks CDATA wrapping")
    return text


def script_item(class_name: str, name: str) -> str:
    src = source_of(name)
    return (
        f'\t\t<Item class="{class_name}" referent="{ref()}">\n'
        "\t\t\t<Properties>\n"
        f'\t\t\t\t<string name="Name">{name}</string>\n'
        f'\t\t\t\t<ProtectedString name="Source"><![CDATA[{src}]]></ProtectedString>\n'
        "\t\t\t</Properties>\n"
        "\t\t</Item>\n"
    )


def container(class_name: str, name: str, children: str = "") -> str:
    out = f'\t<Item class="{class_name}" referent="{ref()}">\n'
    out += "\t\t<Properties>\n"
    out += f'\t\t\t<string name="Name">{name}</string>\n'
    out += "\t\t</Properties>\n"
    out += children
    out += "\t</Item>\n"
    return out


def starter_player(children: str = "") -> str:
    """StarterPlayer locked to first person (CameraMode 1 = LockFirstPerson)."""
    out = f'\t<Item class="StarterPlayer" referent="{ref()}">\n'
    out += "\t\t<Properties>\n"
    out += '\t\t\t<string name="Name">StarterPlayer</string>\n'
    out += '\t\t\t<token name="CameraMode">1</token>\n'
    out += '\t\t\t<float name="CameraMaxZoomDistance">0.5</float>\n'
    out += '\t\t\t<float name="CameraMinZoomDistance">0.5</float>\n'
    out += "\t\t</Properties>\n"
    out += children
    out += "\t</Item>\n"
    return out


def build() -> str:
    COUNTER[0] = 0
    services = []

    # Workspace stays empty on purpose: the server builds the arena so Studio,
    # Rojo and a published place all follow the same code path.
    services.append(container("Workspace", "Workspace"))
    services.append(container("Lighting", "Lighting"))
    services.append(
        container("ServerScriptService", "ServerScriptService", script_item("Script", "Game"))
    )
    services.append(
        starter_player(
            container(
                "StarterPlayerScripts",
                "StarterPlayerScripts",
                script_item("LocalScript", "Client"),
            )
        )
    )

    xml = HEADER + "".join(services) + "</roblox>\n"

    # Fail loudly rather than shipping a place file Studio refuses to open.
    minidom.parseString(xml.encode("utf-8"))
    return xml


def main() -> int:
    xml = build()
    OUT.write_text(xml, encoding="utf-8")
    size = OUT.stat().st_size
    print(f"wrote {OUT.name} ({size / 1024:.1f} KB)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
