var sql = require('mssql');

function checkApp(params, callback, error) {
    new sql.Request()
        .input('appVersion', sql.Int, params.appVersion)
        .input('osType', sql.NVarChar(10), params.osType)
        .input('osVersion', sql.Int, params.osVersion)
        .input('packageName', sql.NVarChar, params.packageName)
        .execute('Node_Api_Manager_CheckApp', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback(recordsets.recordset[0]);
        });
}

module.exports = {
    checkApp: checkApp,
}
