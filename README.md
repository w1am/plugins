# w1am-plugins

Agent plugins for Claude Code and Codex.

## Install in Claude Code

Add the marketplace, then install the plugins you want:

```sh
claude plugin marketplace add w1am/plugins
claude plugin install dev@w1am-plugins
```

Restart Claude Code to load them. To browse the other plugins, run `/plugin` inside Claude Code.

To update:

```sh
claude plugin marketplace update w1am-plugins
claude plugin update dev@w1am-plugins
```

## Install in Codex

Add the marketplace, then install the plugins you want:

```sh
codex plugin marketplace add w1am/plugins
codex plugin add dev@w1am-plugins
```

Start a new Codex session to load them. To see the other plugins, run `codex plugin list`.

To update:

```sh
codex plugin marketplace upgrade w1am-plugins
codex plugin add dev@w1am-plugins
```
