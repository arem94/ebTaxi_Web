const log = require("../helper/log");
const sql = require("mssql");

const config = {
    user: process.env.MSSQL_USERNAME,
    password: process.env.MSSQL_PASSWORD,
    server: process.env.MSSQL_ADDRESS,
    port: Number(process.env.MSSQL_PORT),
    connectionTimeout: 30000,
    requestTimeout: 60000,
    options: {
        encrypt: false,
        trustServerCertificate: true,
        enableArithAbort: true
    },
    pool: {
        max: 30,
        min: 5,
        idleTimeoutMillis: 30000,
        acquireTimeoutMillis: 30000
    }
};

const currentConfig = {
    ...config,
    database: process.env.MSSQL_DATABASE
};

const pools = {
    current: null,
    archives: {}
};

let initPromise = null;
let reconnectTimer = null;
let reconnectDelay = 60000;
let lastAfter = null;
let shuttingDown = false;

function attachPoolErrorHandler(pool, name) {
    pool.on("error", err => {
        log.red(`SQL Pool Error (${name}):`, err.message);

        if (!pool.connected) {
            scheduleReconnect();
        }
    });
}

async function connectCurrent() {
    if (pools.current?.connected) {
        return pools.current;
    }

    // sql.Request() throughout this project uses the mssql global pool.
    // Keep the current database on that same pool for backward compatibility.
    try {
        await sql.close();
    } catch (_) {
        // There may be no global pool to close on first startup.
    }

    const pool = await sql.connect(currentConfig);
    pools.current = pool;
    attachPoolErrorHandler(pool, "current");

    log.green(
        "SQL Server Connected:",
        currentConfig.server,
        currentConfig.database
    );

    return pool;
}

async function connectArchive(database) {
    const existing = pools.archives[database];

    if (existing?.connected) {
        return existing;
    }

    if (existing) {
        try {
            await existing.close();
        } catch (_) {
            // Continue with a fresh archive pool.
        }
        delete pools.archives[database];
    }

    const pool = new sql.ConnectionPool({
        ...config,
        database
    });

    attachPoolErrorHandler(pool, `archive-${database}`);

    try {
        await pool.connect();
        pools.archives[database] = pool;

        log.green(
            "SQL Archive Connected:",
            config.server,
            database
        );

        return pool;
    } catch (err) {
        try {
            await pool.close();
        } catch (_) {}

        throw err;
    }
}

function scheduleReconnect() {
    if (reconnectTimer || shuttingDown) {
        return;
    }

    const delay = reconnectDelay;

    log.yellow(
        `SQL reconnect scheduled in ${Math.round(delay / 1000)} seconds`
    );

    reconnectTimer = setTimeout(async () => {
        reconnectTimer = null;

        try {
            await init(lastAfter);
            reconnectDelay = 60000;
        } catch (err) {
            log.red("SQL reconnect failed:", err.message);
            reconnectDelay = Math.min(reconnectDelay * 2, 300000);
            scheduleReconnect();
        }
    }, delay);

    reconnectTimer.unref?.();
}

async function init(after) {
    if (shuttingDown) {
        throw new Error("SQL is shutting down");
    }

    if (typeof after === "function") {
        lastAfter = after;
    }

    if (initPromise) {
        return initPromise;
    }

    initPromise = (async () => {
        const currentPool = await connectCurrent();

        const result = await currentPool.request().query(`
            SELECT Dore03
            FROM ManageTaxi.dbo.Doreh
        `);

        const databases = result.recordset || [];

        for (const row of databases) {
            const database = row?.Dore03;

            if (!database || database === currentConfig.database) {
                continue;
            }

            try {
                await connectArchive(database);
            } catch (err) {
                log.red(
                    `Cannot connect to SQL archive ${database}:`,
                    err.message
                );
            }
        }

        if (lastAfter) {
            await lastAfter(currentPool);
        }

        log.green("All SQL pools initialized");
        return currentPool;
    })();

    try {
        return await initPromise;
    } catch (err) {
        log.red("SQL Initialization Error:", err.message);
        scheduleReconnect();
        throw err;
    } finally {
        initPromise = null;
    }
}

function getPoolStats() {
    const result = [];
    const allPools = {
        current: pools.current,
        ...pools.archives
    };

    for (const [name, pool] of Object.entries(allPools)) {
        if (!pool) continue;

        const stats = pool.pool || {};

        result.push({
            database: name,
            connected: pool.connected,
            max: stats.max,
            size: stats.size,
            available: stats.available,
            pending: stats.pending,
            borrowed: stats.borrowed
        });
    }

    return result;
}

const monitor = setInterval(() => {
    const stats = getPoolStats();

    if (stats.length) {
        console.log("========== MSSQL POOL STATUS ==========");
        console.table(stats);
    }
}, 30000);

monitor.unref?.();

async function closeAll() {
    shuttingDown = true;

    if (reconnectTimer) {
        clearTimeout(reconnectTimer);
        reconnectTimer = null;
    }

    clearInterval(monitor);

    const archivePools = Object.values(pools.archives);
    await Promise.all(
        archivePools.map(async pool => {
            try {
                await pool.close();
            } catch (err) {
                log.red("Archive pool close error:", err.message);
            }
        })
    );

    try {
        await sql.close();
    } catch (err) {
        log.red("Current SQL pool close error:", err.message);
    }

    pools.current = null;
    pools.archives = {};

    log.yellow("All SQL pools closed");
}

module.exports = init;
module.exports.pools = pools;
module.exports.sql = sql;
module.exports.getPoolStats = getPoolStats;
module.exports.closeAll = closeAll;
