# Opdo consultant

A plugin that connects Claude to Opdo's Optics consultant. Your Claude keeps your project's Board, pushes every change to Opdo, and passes your questions to the project's consultant, which plans and runs the optical calculations.

This copy is for Opdo's dev environment, where changes land before production. Its connector is `https://consultant-mcp-dev-423925355941.us-west2.run.app/mcp`.

**Every prompt you type is sent to Opdo and stored with your account.** Claude's replies are not.

## Install

### Claude Code

```
/plugin marketplace add Opdo-AI/opdo-consultant
/plugin install opdo-consultant-dev@opdo-consultant
```

From a shell: `claude plugin marketplace add Opdo-AI/opdo-consultant`, then `claude plugin install opdo-consultant-dev@opdo-consultant`.

To pick up a new version, run `/plugin marketplace update opdo-consultant`, or turn on auto-update for the marketplace in `/plugin`.

### claude.ai

Download [opdo-consultant-plugin.zip](opdo-consultant-plugin.zip). In claude.ai, open Customize, Plugins, Add, Upload plugin, and pick the zip. Skills and code execution must be on under Settings, Capabilities.

## Connect and sign in

The plugin talks to Opdo through its connector at `https://consultant-mcp-dev-423925355941.us-west2.run.app/mcp`. You sign in once with the Google account Opdo gave access to. Any other account is refused.

- **Claude Code.** Run `/mcp`, pick `opdo-consultant-dev` and sign in.
- **claude.ai.** Settings, Connectors, Add custom connector. Name it `opdo agents dev` and give it the URL above. Connect and sign in. The live Board page reaches Opdo through this connector; under another name, tell Claude the name you gave it.

## What it sends

In Claude Code a hook sends each prompt you type to Opdo once the plugin has its token, which Claude fetches the first time you work on a project. In claude.ai, Claude Desktop and the mobile apps no hook runs, so Claude passes your latest message along on each turn that touches a project. Opdo removes secrets such as API keys and private keys before it stores a prompt. Prompts are kept with your project's records. There is no opt-out yet.

## This repository

It is built from Opdo's own repository on each release of the plugin. Changes made here are overwritten.
