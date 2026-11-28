# Healrow

Visible healing spell buttons beside each party member.

First iteration: while solo and out of combat, display your name and a Holy Light
button targeting yourself. Party support and settings follow later.

## Development

Tests use Busted 2.2.0 with Lua 5.4 in the `fedora` container.
This does not establish compatibility with WoW's embedded Lua runtime.
Busted is development tooling and will not ship with the addon.

Install dependencies inside the Fedora container:

```sh
sudo dnf install lua lua-devel luarocks gcc make
sudo luarocks --lua-version=5.4 install busted 2.2.0-1
```

From the repository root on the host, run `./scripts/busted-host`.
Inside the container, run `busted`. The `.busted` file configures test discovery
under `tests/` and the module search path under `src/`.

### VS Code Testing panel

Install the recommended extension **Busted Test Explorer**
(`bubuabu.busted-test-explorer`). Open Healrow as the workspace folder.
The Testing panel discovers `tests/**/*_spec.lua` and runs tests using
`scripts/busted-host`, which forwards arguments into the `fedora` container.
Run individual tests with their play buttons and inspect failures in Test Results.
If needed, use **Developer: Reload Window** after installing the extension.
The existing **Test Healrow** task also uses the same launcher.

The first test checks that a spell action configuration preserves the supplied
spell ID and targets the player. Its spell ID is a fixture, not a verified
Forever Holy Light ID. No addon manifest or in-game integration exists yet.

## Continuous integration

GitHub Actions runs `busted` on pushes to `main` and pull requests targeting `main`.
The workflow in `.github/workflows/tests.yml` installs Lua 5.4 and Busted 2.2.0
on a fresh Ubuntu runner. Results appear in the repository's Actions tab.
These checks exercise standalone Lua logic, not in-game addon behavior.
