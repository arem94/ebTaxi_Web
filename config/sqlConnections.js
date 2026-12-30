const { pools } = require("./mssql");

function getRequest(period = "current") {
    const pool = pools.archives[period] || pools.current;

    if (!pool || !pool.connected) {
        throw new Error(`MSSQL pool is not ready. Period: ${period}`);
    }

    return pool.request();
}

module.exports = getRequest;
