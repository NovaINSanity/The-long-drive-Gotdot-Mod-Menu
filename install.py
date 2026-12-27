"""Installer / uninstaller for TLD Mod Menu (Godot 4.8 build of The Long Drive).

Installs mod/mod_menu.gd into %APPDATA%\\TLD\\mods\\mod_menu.gd and registers
TLDModMenu as a Godot autoload in %APPDATA%\\TLD\\override.cfg without touching
any original Steam game files.

Usage:
  python install.py            # install / update mod menu
  python install.py uninstall  # cleanly remove mod menu
  python install.py status     # check installation status
"""
import os
import re
import shutil
import sys

AUTOLOAD_KEY = "TLDModMenu"
AUTOLOAD_VAL = '"*user://mods/mod_menu.gd"'


def get_tld_user_dir() -> str:
    appdata = os.environ.get("APPDATA")
    if not appdata:
        raise RuntimeError("APPDATA environment variable not found.")
    return os.path.join(appdata, "TLD")


def update_override_cfg(cfg_path: str, install: bool) -> None:
    lines: list[str] = []
    if os.path.exists(cfg_path):
        with open(cfg_path, "r", encoding="utf-8") as f:
            lines = f.read().splitlines()

    # Parse sections preserving exact Godot ConfigFile syntax
    out: list[str] = []
    in_autoload = False
    found_section = False
    wrote_key = False
    key_re = re.compile(rf"^\s*{re.escape(AUTOLOAD_KEY)}\s*=")

    for line in lines:
        stripped = line.strip()
        if stripped.startswith("[") and stripped.endswith("]"):
            if in_autoload and install and not wrote_key:
                out.append(f"{AUTOLOAD_KEY}={AUTOLOAD_VAL}")
                wrote_key = True
            sec_name = stripped[1:-1].strip()
            in_autoload = (sec_name == "autoload")
            if in_autoload:
                found_section = True
            out.append(line)
            continue

        if in_autoload and key_re.match(line):
            if install and not wrote_key:
                out.append(f"{AUTOLOAD_KEY}={AUTOLOAD_VAL}")
                wrote_key = True
            # On uninstall (or duplicate), skip existing line
            continue

        out.append(line)

    if install:
        if not found_section:
            if out and out[-1].strip() != "":
                out.append("")
            out.append("[autoload]")
            out.append("")
            out.append(f"{AUTOLOAD_KEY}={AUTOLOAD_VAL}")
        elif not wrote_key:
            out.append(f"{AUTOLOAD_KEY}={AUTOLOAD_VAL}")
        os.makedirs(os.path.dirname(cfg_path), exist_ok=True)
        with open(cfg_path, "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(out).rstrip() + "\n")
    else:
        # Clean up empty [autoload] section if nothing else is inside it
        cleaned = _strip_empty_sections(out)
        non_empty = [l for l in cleaned if l.strip() and not l.strip().startswith(";")]
        if not non_empty:
            if os.path.exists(cfg_path):
                os.remove(cfg_path)
        else:
            with open(cfg_path, "w", encoding="utf-8", newline="\n") as f:
                f.write("\n".join(cleaned).rstrip() + "\n")


def _strip_empty_sections(lines: list[str]) -> list[str]:
    sections: list[tuple[str | None, list[str]]] = []
    cur_header: str | None = None
    cur_body: list[str] = []
    for line in lines:
        s = line.strip()
        if s.startswith("[") and s.endswith("]"):
            sections.append((cur_header, cur_body))
            cur_header = line
            cur_body = []
        else:
            cur_body.append(line)
    sections.append((cur_header, cur_body))

    result: list[str] = []
    for header, body in sections:
        if header is None:
            result.extend(body)
        else:
            has_keys = any(b.strip() and not b.strip().startswith(";") for b in body)
            if has_keys:
                result.append(header)
                result.extend(body)
    return result


def do_install() -> None:
    here = os.path.dirname(os.path.abspath(__file__))
    src = os.path.join(here, "mod", "mod_menu.gd")
    if not os.path.exists(src):
        raise SystemExit(f"Missing mod script: {src}")

    user_dir = get_tld_user_dir()
    mods_dir = os.path.join(user_dir, "mods")
    os.makedirs(mods_dir, exist_ok=True)
    dst = os.path.join(mods_dir, "mod_menu.gd")
    shutil.copy2(src, dst)
    parts_src = os.path.join(here, "mod", "tldmm_parts.gd")
    if os.path.exists(parts_src):
        shutil.copy2(parts_src, os.path.join(mods_dir, "tldmm_parts.gd"))

    cfg_path = os.path.join(user_dir, "override.cfg")
    update_override_cfg(cfg_path, install=True)

    print("=== TLD Mod Menu Installed ===")
    print(f"Mod script : {dst}")
    print(f"Override   : {cfg_path}")
    print("Launch The Long Drive from Steam as normal, then press F10 or Insert!")


def do_uninstall() -> None:
    user_dir = get_tld_user_dir()
    dst = os.path.join(user_dir, "mods", "mod_menu.gd")
    cfg_path = os.path.join(user_dir, "override.cfg")

    if os.path.exists(dst):
        os.remove(dst)
    parts_dst = os.path.join(user_dir, "mods", "tldmm_parts.gd")
    if os.path.exists(parts_dst):
        os.remove(parts_dst)
    cfg_mod = os.path.join(user_dir, "mods", "mod_menu_config.cfg")
    if os.path.exists(cfg_mod):
        os.remove(cfg_mod)
    mods_dir = os.path.join(user_dir, "mods")
    if os.path.isdir(mods_dir) and not os.listdir(mods_dir):
        os.rmdir(mods_dir)

    if os.path.exists(cfg_path):
        update_override_cfg(cfg_path, install=False)

    print("=== TLD Mod Menu Uninstalled ===")
    print("The Long Drive is back to 100% vanilla.")


def do_status() -> None:
    user_dir = get_tld_user_dir()
    dst = os.path.join(user_dir, "mods", "mod_menu.gd")
    cfg_path = os.path.join(user_dir, "override.cfg")
    print(f"User dir     : {user_dir}")
    print(f"mod_menu.gd  : {'INSTALLED' if os.path.exists(dst) else 'not installed'}")
    if os.path.exists(cfg_path):
        with open(cfg_path, "r", encoding="utf-8") as f:
            txt = f.read()
        print(f"override.cfg : present (autoload registered={AUTOLOAD_KEY in txt})")
    else:
        print("override.cfg : not present")


if __name__ == "__main__":
    cmd = sys.argv[1].lower() if len(sys.argv) > 1 else "install"
    if cmd in ("install", "-i", "--install"):
        do_install()
    elif cmd in ("uninstall", "remove", "-u", "--uninstall"):
        do_uninstall()
    elif cmd in ("status", "-s", "--status"):
        do_status()
    else:
        raise SystemExit(f"Unknown command: {cmd} (expected install, uninstall, or status)")
