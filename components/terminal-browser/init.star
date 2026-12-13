# components/terminal-browser.star
#
# platforms: ["macos", "linux"]
# after:     ["@stdlib//components/brew"]
#
# terminal-browser — a Chromium-based web browser rendered inside the terminal
# over the kitty graphics protocol (https://github.com/zenbu-labs/terminal-browser).
# macOS: Homebrew cask. Linux: official install script.

platforms = ["macos", "linux"]
after = ["@stdlib//components/brew"]

_LINUX_INSTALL = "curl -fsSL https://terminal-browser.sh/install | bash"
_LINUX_ENV = {"TERMINAL_BROWSER_SKIP_SETUP": "1"}

def _bin_dir(ctx):
    return ctx.env("XDG_BIN_HOME") or (ctx.home + "/.local/bin")

def _data_dir(ctx):
    return ctx.env("XDG_DATA_HOME") or (ctx.home + "/.local/share")

def install(ctx):
    p = platform()
    if p.os == "macos":
        pkg(manager = "brew", name = "terminal-browser", cask = True)
    elif p.os == "linux":
        r = ctx.run("bash", ["-c", _LINUX_INSTALL], env = _LINUX_ENV)
        if r.exit_code != 0:
            fail("terminal-browser: install failed: " + r.stderr)

def verify(ctx):
    p = platform()
    if p.os == "linux":
        ctx.add_path(_bin_dir(ctx))
    r = ctx.run("terminal-browser", ["--version"])
    if r.exit_code != 0:
        fail("terminal-browser: `terminal-browser --version` failed: " + r.stderr)

def upgrade(ctx):
    p = platform()
    if p.os == "macos":
        uppkg(manager = "brew", name = "terminal-browser", cask = True)
    elif p.os == "linux":
        r = ctx.run("bash", ["-c", _LINUX_INSTALL], env = _LINUX_ENV)
        if r.exit_code != 0:
            fail("terminal-browser: upgrade failed: " + r.stderr)

def uninstall(ctx):
    p = platform()
    if p.os == "macos":
        unpkg(manager = "brew", name = "terminal-browser", cask = True)
    elif p.os == "linux":
        ctx.run("rm", ["-rf", _bin_dir(ctx) + "/terminal-browser", _data_dir(ctx) + "/terminal-browser"])
