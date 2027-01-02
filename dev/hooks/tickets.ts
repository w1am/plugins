import type { Register } from 'claude-code'

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    await $.command.register({
      name: 'tickets',
      description: "Browse this repository's epics and tickets, and start agents on them",
      immediate: true,
      isTerminalOnly: true,
    })

    return next(e)
  })

  on('command.run', { command: 'tickets' }, async $ => {
    const tickets = `${$.plugin.root}/bin/tickets`

    const store = await $.process.run([tickets, 'path'])
    if (store.exitCode !== 0) return { text: store.stderr.trim(), isTextDisplayOnly: true }

    const menu = await $.process.run([tickets], { terminal: true })
    return {
      text: menu.exitCode === 0 ? 'Closed tickets.' : `tickets exited with ${menu.exitCode}.`,
      isTextDisplayOnly: true,
    }
  })
}
