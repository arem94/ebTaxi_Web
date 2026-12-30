var sql = require('mssql');
const basic = require('../../config/basic');
const { config } = require('../../config/path');


function getRatingItems(params, callback, error) {
    new sql.Request()
        .input('refNum', sql.NVarChar(10), params.refNum)
        .execute('Node_Api_Survey_RatingItems_View', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback(recordsets.recordset);

        });
}

function addRating(params, callback, error) {
    new sql.Request()
        .input('rate', sql.Int, params.rate)
        .input('refNum', sql.NVarChar(10), params.refNum)
        .input('ratingItems', sql.NVarChar(30), params.ratingItems)
        .input('feedbackText', sql.NVarChar(200), params.feedbackText)
        .execute('Node_Api_Survey_Rating_Add', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            var result = { status: true }
            callback(result);
        });
}

function getDriverPosition(params, callback, error) {
    new sql.Request()
        .input('refNum', sql.NVarChar(10), params.refNum)
        .execute('Node_Api_Survey_DriverPosition_View', function (err, recordsets) {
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

function getTripDetails(params, callback, error) {
    new sql.Request()
        .input('refNum', sql.NVarChar(10), params.refNum)
        .execute('Node_Api_Survey_Trip_View', function (err, recordsets) {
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
    getRatingItems: getRatingItems,
    addRating: addRating,
    getDriverPosition: getDriverPosition,
    getTripDetails: getTripDetails,
}


