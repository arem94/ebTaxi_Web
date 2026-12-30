var sql = require('mssql');


function insertFileToDB(fileName, contentType, file, callback, error) {
    new sql.Request()
        .input('File', sql.Image, file)
        .input('FileName', sql.NVarChar(100), fileName)
        .input('ContentType', sql.NVarChar(100), contentType)
        .execute('NodeApi_File_Insert', function (err, recordsets) {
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


function getFileFromDB(streamId, callback, error) {
    new sql.Request()
        .input('StreamId', sql.NVarChar(100), streamId)
        .execute('NodeApi_File_View', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            if (recordsets.recordset.length > 0) {
                callback(recordsets.recordset[0])
                return;
            }
            return 'Image Not Found';
        });
}

module.exports = {
    insertFileToDB: insertFileToDB,
    getFileFromDB: getFileFromDB
}


