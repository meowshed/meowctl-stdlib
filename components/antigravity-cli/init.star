# components/antigravity-cli.star
#
# platforms: ["macos", "linux"]
# after:     ["@stdlib//components/brew"]
#
# Google Antigravity CLI (`agy`) — terminal interface for Antigravity agents
# (https://antigravity.google/download/).
# macOS: Homebrew cask `antigravity-cli`. Linux: official install script.

platforms = ["macos", "linux"]
after = ["@stdlib//components/brew"]

_LINUX_INSTALL = "curl -fsSL https://antigravity.google/cli/install.sh | bash"

def install(ctx):
    p = platform()
    if p.os == "macos":
        pkg(manager = "brew", name = "antigravity-cli", cask = True)
    elif p.os == "linux":
        r = ctx.run("bash", ["-c", _LINUX_INSTALL])
        if r.exit_code != 0:
            fail("antigravity-cli: install failed: " + r.stderr)

def verify(ctx):
    p = platform()
    if p.os == "linux":
        ctx.add_path(ctx.home + "/.local/bin")
    r = ctx.run("agy", ["--version"])
    if r.exit_code != 0:
        fail("antigravity-cli: `agy --version` failed: " + r.stderr)

def upgrade(ctx):
    p = platform()
    if p.os == "macos":
        uppkg(manager = "brew", name = "antigravity-cli", cask = True)
    elif p.os == "linux":
        ctx.add_path(ctx.home + "/.local/bin")
        r = ctx.run("agy", ["update"])
        if r.exit_code != 0:
            fail("antigravity-cli: upgrade failed: " + r.stderr)

def uninstall(ctx):
    p = platform()
    if p.os == "macos":
        unpkg(manager = "brew", name = "antigravity-cli", cask = True)
    elif p.os == "linux":
        ctx.run("rm", ["-f", ctx.home + "/.local/bin/agy"])
