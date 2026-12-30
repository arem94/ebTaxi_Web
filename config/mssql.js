const log = require("../helper/log");
const sql = require('mssql');


const config = {
    user: process.env.MSSQL_USERNAME,
    password: process.env.MSSQL_PASSWORD,
    server: process.env.MSSQL_ADDRESS,
    port: parseInt(process.env.MSSQL_PORT),
    connectionTimeout: 15000,
    requestTimeout: 60000,
    driver: require('mssql/lib/tedious'),
    options: {
        encrypt: false, // Use this if you're on Windows Azure 
        trustedConnection: true,
        enableArithAbort: true
    },
    pool: {
        max: 30,
        min: 5,
        idleTimeoutMillis: 30000
    }
}
const currentConfig = {
    ...config,
    database: process.env.MSSQL_DATABASE
}
const archiveConfig = {
    ...config,
    database: 'EbTaxi_1404'

}

const pools = {
    current: null,
    archives: {}
};


const init = async (after) => {
    //اتصال اصلی
    sql.connect(currentConfig).then(pool => {
        pool.request
        if (after)
            after(pool)
        pools.current = pool
    }).then(async res => {
        log.green('SQL Server Connected to :', pools.current.config.server, pools.current.config.database, ' :)');

        var result = await pools.current.request().query('select * from ManageTaxi.dbo.Doreh')
        var databases = result.recordsets[0]
        for (const db of databases) {
            if (db.Dore03 == currentConfig.database) continue;
            try {
                log.yellow('try Connecting to other Sql Branch...')
                var dbConfig = { ...config, database: db?.Dore03 }
                var pool = await new sql.ConnectionPool(dbConfig).connect();
                pools.archives[db?.Dore03] = pool;

                log.green('SQL Server Connected to :', dbConfig.server, dbConfig?.database, ' :)');
            } catch (err) {
                log.red('SQL Server Can not connect to', db?.Dore03);
            }
        }

    }).catch(err => {
        if (err) {
            log.red('SQL Server Connection error: ' + err)
            log.cyan(new Date(), 'Try Reconnect after 2 min')
            setTimeout(() => {
                init(after)

            }, 60000);
            return;
        }
    });


    //اتصال فرعی



}


module.exports = init;
module.exports.pools = pools;
module.exports.sql = sql;
