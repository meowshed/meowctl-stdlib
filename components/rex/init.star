# components/rex.star
#
# platform: ["macos", "linux"]
#
# Rex, a terminal and multiplexer built on the libghostty core.
# macOS: Rex.app, from the disk image the stable appcast names. Homebrew has no
# cask for it. The app updates itself through Sparkle, so upgrade leaves it alone.
# Linux: the server only, through the official install script, which adds the
# Rex repository to the system package manager.
#
# On macOS the CLI is linked into ~/.local/bin, because Rex looks for `rex`
# there when it connects to this Mac over SSH, and an SSH shell has no PATH
# into the app bundle.

platforms = ["macos", "linux"]

_APP = "/Applications/Rex.app"

# The CLI the app bundles; the server copies it under Application Support on
# first launch, so this is the one copy present straight after install.
_CLI = _APP + "/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex"

_APPCAST = "https://blob.superlogical.com/public/rex-app/stable/appcast.xml"

# Superlogical's Developer ID team, checked so a swapped download is refused.
_TEAM = "AG92C3PT77"

_LINUX_INSTALL = "curl -fsSL https://pkgs.superlogical.com/rex/install.sh | sh"

# Downloads the disk image the appcast names, checks its signature and copies
# Rex.app into /Applications.
_MACOS_INSTALL = """
set -eu
work=$(mktemp -d)
trap 'hdiutil detach -quiet "$work/mnt" 2>/dev/null || true; rm -rf "$work"' EXIT
url=$(curl -fsSL '%s' | grep -o 'url="[^"]*\\.dmg"' | head -n 1 | cut -d '"' -f 2)
[ -n "$url" ] || { echo "rex: the appcast names no disk image" >&2; exit 1; }
curl -fsSL -o "$work/rex.dmg" "$url"
hdiutil attach -quiet -nobrowse -readonly -mountpoint "$work/mnt" "$work/rex.dmg"
codesign --verify --deep --strict "$work/mnt/Rex.app"
codesign -dv "$work/mnt/Rex.app" 2>&1 | grep -qx 'TeamIdentifier=%s'
ditto "$work/mnt/Rex.app" '%s'
""" % (_APPCAST, _TEAM, _APP)

def _linux_unpkg():
    p = platform()
    if p.distro_like == "debian":
        unpkg(manager = "apt", name = "rex")
    elif p.distro_like == "fedora":
        unpkg(manager = "dnf", name = "rex")
    elif p.distro_like == "arch":
        unpkg(manager = "pacman", name = "rex")
    elif p.distro == "alpine" or p.distro_like == "alpine":
        unpkg(manager = "apk", name = "rex")

def _link_cli(ctx):
    d = ctx.home + "/.local/bin"
    ctx.mkdir(d)
    ctx.run("ln", ["-sfn", _CLI, d + "/rex"])

def install(ctx):
    p = platform()
    if p.os == "macos":
        if not ctx.file_exists(_APP):
            r = ctx.run("bash", ["-c", _MACOS_INSTALL])
            if r.exit_code != 0:
                fail("rex: install failed: " + r.stderr)
        _link_cli(ctx)
    elif p.os == "linux":
        ctx.run("bash", ["-c", _LINUX_INSTALL], interactive = True)

def verify(ctx):
    p = platform()
    cli = _CLI if p.os == "macos" else "rex"
    r = ctx.run(cli, ["version"])
    if r.exit_code != 0:
        fail("rex: `rex version` failed: " + r.stderr)

def upgrade(ctx):
    p = platform()
    if p.os == "macos":
        ctx.log("rex: Rex.app updates itself; check with Rex > Check for Updates")
        _link_cli(ctx)
    elif p.os == "linux":
        # The script upgrades an installed Rex, as the Rex docs on upgrading say.
        ctx.run("bash", ["-c", _LINUX_INSTALL], interactive = True)

def uninstall(ctx):
    p = platform()
    if p.os == "macos":
        ctx.remove_symlink(ctx.home + "/.local/bin/rex")
        ctx.run("rm", ["-rf", _APP])
    elif p.os == "linux":
        _linux_unpkg()
