import type { EngineInterface, Register } from 'claude-code'

import { ledgerSql } from './ledger'

// Absolute so sessions the desktop app starts, with a bare PATH, still find it.
const SQLITE = '/run/current-system/sw/bin/sqlite3'
const POLL_MS = 60_000

let lastWritten: string | undefined
let queue = Promise.resolve()

const write = async ($: EngineInterface, sessionId: string) => {
  const { cost } = await $.session.usage()
  if (cost === undefined) return

  // A stale reading written after a newer one looks like a resumed session and is counted twice.
  const reading = `${sessionId}:${cost.usd}`
  if (reading === lastWritten) return

  try {
    const home = await $.env.get('HOME')
    const { exitCode, stderr } = await $.process.run([SQLITE, '-cmd', '.timeout 5000', `${home}/.claude/cost.db`], {
      stdin: ledgerSql(sessionId, cost.usd),
    })
    if (exitCode === 0) lastWritten = reading
    $.ui.status(exitCode === 0 ? undefined : `cost ledger: ${stderr.trim().slice(0, 60)}`)
  } catch (error) {
    $.ui.status(`cost ledger: ${String(error).slice(0, 60)}`)
  }
}

const record = ($: EngineInterface, sessionId: string) => (queue = queue.then(() => write($, sessionId)))

export const register: Register = on => {
  // Catches spend after the last turn (background agents, title generation) when the
  // terminal closes without a session.end.
  on('session.start', async ($, e, next) => {
    $.clock.every(POLL_MS, async () => record($, await $.session.id()))
    return next(e)
  })

  on('turn.complete', async ($, e, next) => {
    await record($, await $.session.id())
    return next(e)
  })

  on('session.end', async ($, e, next) => {
    await record($, e.sessionId)
    return next(e)
  })
}
