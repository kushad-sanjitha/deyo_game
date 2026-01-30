import { format } from 'date-fns'
import fs from 'fs'
import fsPromises from 'fs/promises'
import path from 'path'
import { v4 as uuid } from 'uuid'
import { fileURLToPath } from "url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);


export const logEvents = async (message, logFileName) => {
    const dateTime = format(new Date(), 'yyyyMMdd\tHH:mm:ss')
    const logItem = `${dateTime}\t${uuid()}\t${message}\n`

    try {
        const logsDir = path.join(__dirname, '..', 'logs')
        if (!fs.existsSync(logsDir)) {
            await fsPromises.mkdir(logsDir, { recursive: true })
        }
        await fsPromises.appendFile(path.join(logsDir, logFileName), logItem)
    } catch (err) {
        // Fallback to console logging if file system is not writable
        console.error('Failed to write to log file:', err.message)
        console.log(`LOG: ${logItem.trim()}`)
    }
}

export const logger = (req, res, next) => {
    logEvents(`${req.method}\t${req.url}\t${req.headers.origin}`, 'reqLog.log')
    console.log(`${req.method} ${req.path}`)
    next()
}
