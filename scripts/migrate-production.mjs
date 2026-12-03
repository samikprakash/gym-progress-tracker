import { mkdirSync } from 'node:fs'
import { dirname } from 'node:path'
import Database from 'better-sqlite3'
import { drizzle } from 'drizzle-orm/better-sqlite3'
import { migrate } from 'drizzle-orm/better-sqlite3/migrator'

const databasePath = (process.env.DATABASE_URL ?? '/data/gym-tracker.db').replace(/^file:/, '')
mkdirSync(dirname(databasePath), { recursive: true })
const sqlite = new Database(databasePath)
try {
  migrate(drizzle(sqlite), { migrationsFolder: './drizzle' })
} finally {
  sqlite.close()
}
