# Healrow

Visible healing spell buttons beside each party member.

First iteration: while solo and out of combat, display your name and a Holy Light
button targeting yourself. Party support and settings follow later.

## Development

Lua is installed inside the `fedora` development container.
From the host, run `distrobox enter --name fedora -- lua tests/run.lua`
from the repository root. The VS Code test task uses this command.

Run `lua tests/run.lua` from the repository root. Development currently uses Lua 5.4;
this does not establish compatibility with WoW's embedded Lua runtime.
In VS Code, use **Tasks: Run Test Task**.

The first test passes: a spell action configuration preserves the supplied spell ID
and targets the player. Its spell ID is a fixture, not a verified Forever Holy Light ID.
No addon manifest or in-game integration exists yet.

## Continuous integration

GitHub Actions runs `lua5.4 tests/run.lua` on pushes to `main` and pull requests targeting `main`.
The workflow is defined in `.github/workflows/tests.yml` and runs on a fresh
Ubuntu runner with Lua 5.4 installed. Results appear in the repository's Actions tab.
These checks exercise standalone Lua logic, not in-game addon behavior.
