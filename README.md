# Opdo consultant

A plugin that connects Claude to Opdo's Optics consultant. Your Claude keeps a Board for each project and works with the consultant, which plans the work and runs the optical calculations on Opdo's servers. You decide what runs, with a Go.

This copy is for Opdo's dev environment, where changes land before production. Its connector is `https://consultant-mcp-dev-423925355941.us-west2.run.app/mcp`.

**Every prompt you type is sent to Opdo and stored with your account.** Claude's replies are not. There is no opt-out yet.

## Before you start

You need the Google account Opdo invited. The sign-in refuses any other account.

## Install in claude.ai or Claude Desktop

1. Download [opdo-consultant-plugin.zip](opdo-consultant-plugin.zip) from this repository.
2. Open Customize, Plugins, Add, Upload plugin, and pick the zip.
3. Under Settings, Capabilities, turn on skills and code execution.
4. **Add the connector yourself, even though the plugin already shows one.** After the upload, claude.ai lists a connector that came with the plugin, and it may say Connected. The live Board can't use that one. It needs a second connector of your own. Open Settings, Connectors, Add custom connector. Name it exactly `opdo agents dev` and give it this URL: `https://consultant-mcp-dev-423925355941.us-west2.run.app/mcp`
5. Press Connect and sign in with your invited Google account.
6. The first time Claude uses the connector, it shows you a link to Opdo's terms. Open it and press Accept. Then ask again.

Skip step 4 and the Board says it needs a connector named `opdo agents dev`. Click Add connector there, or go to Settings, Connectors, Add custom connector, with that exact name and the URL above. Under another name, tell Claude the name you gave it.

## Install in Claude Code

```
/plugin marketplace add Opdo-AI/opdo-consultant
/plugin install opdo-consultant-dev@opdo-consultant
/mcp
```

In `/mcp`, pick `opdo-consultant-dev` and sign in with your invited Google account. From a shell, the first two are `claude plugin marketplace add Opdo-AI/opdo-consultant` and `claude plugin install opdo-consultant-dev@opdo-consultant`.

The first time Claude uses the connector, it shows you a link to Opdo's terms. Open it, press Accept, and ask again.

To pick up a new version, run `/plugin marketplace update opdo-consultant`, or turn on auto-update for the marketplace in `/plugin`. The terminal can't draw the Board, so Claude tells you what changed.

## Your first 5 minutes

1. Say what you want worked out, and that it is a project: "Start a project: a 1:1 relay lens for a slit, 450 to 650 nm, NA 0.1, MTF above 0.5 at 30 lp/mm." Attach the spec sheet if you have one.
2. Claude checks with you, starts the project and shows the Board: the goal, your specs and assumptions. It is nearly empty at first. That is normal.
3. The consultant asks a round of questions on the open specs, each with a recommended answer. Reply yes to take them, or give your own numbers.
4. It proposes an idea: what it will find out, the calcs it plans and a budget in minutes. Say go in chat, or press Go on the Board. The Board then updates itself every 30 seconds.

No Go button? The Board shows a line like "Needs numbers on s1". Answer that first.

## Four kinds of ask

| Ask | What happens | Kept? |
| --- | --- | --- |
| Question | Answered in chat. A judgment call gets a second opinion from the consultant. | No |
| Brainstorm | Quick and shallow. You talk ideas through; the good ones get a check. | No, unless you keep an idea on a Board |
| Estimate | A rough number, labelled an estimate, with its basis. | No, never on the Board |
| Project | A Board. The consultant drafts the workflow, you sign it off with Go, and the steps run. | Yes, every version |

Claude sorts each ask and says which kind when it isn't obvious. For a real number, ask for a project.

## The Board's controls

| Button | What it does |
| --- | --- |
| Go | Signs off an idea, or a calc marked as needing a Go, with its minutes. |
| Pick | Chooses one of two options when specs conflict or a must can't be met. |
| Stop | Stops a running step. Its files are kept. |
| Steer | Sends a running step one line of direction. |
| Done | Closes a task the consultant left you, with a one-line answer. |
| Upload | Hands the consultant a file: a spec sheet, a paper, a Zemax file. Up to 30 MB. |

Each one works in chat too. Just tell Claude.

## Good to know

- **What is sent.** In Claude Code a hook sends each prompt you type once the plugin has its token, which Claude fetches the first time you work on a project. In claude.ai, Claude Desktop and the mobile apps, Claude passes your latest message along on each turn that touches a project. Opdo removes secrets such as API keys before it stores a prompt.
- **Probe numbers are provisional.** A probe is a short test, before your Go, of whether a number is possible at all. It is never a result.
- **Nothing runs on an idea until you give its Go.** Probes are the one exception, up to 30 minutes per idea.
- **Times are in minutes.** Claude never quotes a price.

## Stuck?

- Claude says you're not signed in: reconnect the connector, or run `/mcp` in Claude Code.
- The Board says it needs a connector, `opdo agents dev`, not set up yet: the plugin's own connector is not enough. Click Add connector there, or open Settings, Connectors, Add custom connector, name it exactly `opdo agents dev` and give it `https://consultant-mcp-dev-423925355941.us-west2.run.app/mcp`.
- The Board says it is a snapshot: tell Claude your connector's name and ask it to republish.
- Anything else: contact the person at Opdo who invited you.

## This repository

It is built from Opdo's own repository on each release of the plugin. Changes made here are overwritten.
