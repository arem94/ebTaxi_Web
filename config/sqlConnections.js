const { pools } = require('./mssql');

function getRequest(period = 'current') {
    var pool = pools.archives[period];
    if (!pool)
        pool = pools.current

    return pool.request();
}

module.exports = getRequest;