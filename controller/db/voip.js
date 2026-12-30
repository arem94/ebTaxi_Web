var sql = require('mssql');
var sms = require('../sms/index')
function saveCallerId(params, callback, error) {
    new sql.Request()
        .input('phone', sql.NVarChar(20), params?.phone)
        .input('userId', sql.Int, params?.userId)
        .input('uuid', sql.NVarChar(32), params?.uuid)
        .input('queueNum', sql.NVarChar(30), params?.queueNum)
        .input('type', sql.NVarChar, params?.type)
        .execute('Node_Api_Voip_SaveCallerId', function (err, recordsets) {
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
function addRing(params, callback, error) {
    new sql.Request()
        .input('number', sql.NVarChar(15), params?.number)
        .input('uniqueId', sql.NVarChar(30), params?.uniqueId)
        .execute('Node_Api_Voip_AddRing', function (err, recordsets) {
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

function driverStationIO(params, callback, error) {
    new sql.Request()
        .input('status', sql.Int, params?.status)
        .input('driverCode', sql.Int, params?.driverCode)
        .input('drvMobile', sql.NVarChar(30), params?.drvMobile)
        .input('stCode', sql.Int, params?.stCode)
        .execute('Node_Api_Voip_Driver_Station_IO', function (err, recordsets) {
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

function updateReplyStatus(params, callback, error) {
    new sql.Request()
        .input('tripCode', sql.Int(15), params?.tripCode)
        .input('actionCode', sql.NVarChar(100), params?.actionCode)
        .input('replyStatus', sql.NVarChar(100), params?.replyStatus)
        .execute('Node_Api_Voip_UpdateReplyStatus', function (err, recordsets) {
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
function updateActionCode(params, callback, error) {
    new sql.Request()
        .input('tripCode', sql.Int(15), params?.tripCode)
        .input('actionCode', sql.VarChar(100), params?.actionCode)
        .execute('Node_Api_Voip_UpdateActionCode', function (err, recordsets) {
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
function drvCode2drvMobile(driverCode, callback, error) {
    new sql.Request()
        .input('driverCode', sql.BigInt, driverCode)
        .execute('Node_Api_Voip_DriverCode2DriverMobile', function (err, recordsets) {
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
function drvCode2gstMobile(driverCode, callback, error) {
    new sql.Request()
        .input('driverCode', sql.BigInt, driverCode)
        .execute('Node_Api_Voip_DriverCode2GuestMobile', function (err, recordsets) {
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
function drvMobile2drvCode(driverMobile, callback, error) {
    new sql.Request()
        .input('driverMobile', sql.NVarChar(11), driverMobile)
        .execute('Node_Api_Voip_DriverMobile2DriverCode', function (err, recordsets) {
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
function drvMobile2gstMobile(driverMobile, callback, error) {
    new sql.Request()
        .input('driverMobile', sql.NVarChar(11), driverMobile)
        .execute('Node_Api_Voip_DriverMobile2GuestMobile', function (err, recordsets) {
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
function gstMobile2drvMobile(guestMobile, callback, error) {
    new sql.Request()
        .input('guestMobile', sql.NVarChar(11), guestMobile)
        .execute('Node_Api_Voip_GustMobile2DriverMobile', function (err, recordsets) {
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
function getOperatorInfo(params, callback, error) {
    new sql.Request()
        .input('sipCode', sql.NVarChar(11), params?.sipCode)
        .input('opCode', sql.Int, params?.opCode)
        .execute('Node_Api_Voip_OpInfo', function (err, recordsets) {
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
function getTripStatusByTel(tel, callback, error) {
    new sql.Request()
        .input('tel', sql.NVarChar(11), tel)
        .execute('Node_Api_Voip_GetTripStatusByTel', function (err, recordsets) {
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

function tripCancel(params, callback, error) {
    new sql.Request()
        .input('tripCode', sql.Int, params?.tripCode)
        .input('typeStatus', sql.TinyInt, params?.typeStatus)
        .execute('Node_Api_Voip_Trip_Cancel', function (err, recordsets) {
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
function tripCode2PassengerMobile(tripCode, callback, error) {
    new sql.Request()
        .input('tripCode', sql.Int, tripCode)
        .execute('Node_Api_Voip_TripCode2PassengerMobile', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback(recordsets.recordset[0].mobile);
        });
}
function addOutboundCallDetails(params, callback, error) {
    new sql.Request()
        .input('voipId', sql.NVarChar, params?.uniqueId)
        .input('metadata', sql.NVarChar, params?.metadata)
        .input('opCode', sql.Int, params?.opUserId)
        .input('opSip', sql.Int, params?.opSip)
        .input('duration', sql.Int, params?.duration)
        .input('status', sql.NVarChar, params?.status)
        .input('endDate', sql.Numeric(18, 0), params?.calldate)
        .input('dst', sql.NVarChar, params?.dst)
        .execute('Node_Api_Voip_SaveOutboundCall', function (err, recordsets) {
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
function getCallNotifyOpShortageList(opCount, callback, error) {
    new sql.Request()
        .input('opCount', sql.Int, opCount)
        .execute('Node_Api_Voip_CallNotify_Shortage_Op_List', function (err, recordsets) {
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
function stationIO(params, callback, error) {
    new sql.Request()
        .input('stCode', sql.Int, params?.stCode)
        .input('driverCode', sql.Int, params?.driverCode)
        .input('status', sql.Int, params?.status)
        .execute('Node_Api_Voip_Driver_StationIO', function (err, recordsets) {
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
function verifyMobile(params, callback, error) {
    new sql.Request()
        .input('phoneNumber', sql.Int, params?.driverMobile)
        .input('driverCode', sql.Int, params?.driverCode)

        .execute('Node_Api_Voip_Verify', function (err, recordsets) {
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


function addCallInfo(params, callback, error) {
    new sql.Request()
        .input('voiceId', sql.VarChar, params?.uniqueId)
        .input('queue', sql.VarChar, params?.queue)
        .input('caller', sql.VarChar, params?.caller)
        .input('did', sql.VarChar, params?.did)
        .input('callerPriority', sql.Int, params?.callerPriority)
        .input('startTime', sql.Numeric(18, 0), params?.startTime)
        .input('answerTime', sql.Numeric(18, 0), params?.answerTime)
        .input('endTime', sql.Numeric(18, 0), params?.endTime)
        .input('status', sql.VarChar, params?.status)
        .input('reason', sql.VarChar, params?.reason)
        .input('holdTime', sql.Int, params?.holdTime)
        .input('talkTime', sql.Int, params?.talkTime)
        .input('opCode', sql.Int, params?.operatorAnswered?.userId)
        .input('opSipCode', sql.Int, params?.operatorAnswered?.number)
        .input('opWaitTime', sql.Int, params?.operatorAnswered?.waitTime)
        .input('nonAnswered', sql.NVarChar, JSON.stringify(params?.nonAnswered))
        .input('canceledOperators', sql.NVarChar, JSON.stringify(params?.canceledOperators))
        .execute('Node_Api_Voip_AddCallInfo', function (err, recordsets) {
            if (err) {
                console.log(err)
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(err);
                }
                return
            }
            callback(recordsets.recordset[0]);
        });
}

module.exports = {
    saveCallerId,
    updateActionCode,
    updateReplyStatus,
    addRing,
    drvCode2drvMobile,
    drvCode2gstMobile,
    drvMobile2drvCode,
    drvMobile2gstMobile,
    gstMobile2drvMobile,
    getTripStatusByTel,
    tripCancel,
    tripCode2PassengerMobile,
    addCallInfo,
    addOutboundCallDetails,
    getOperatorInfo,
    getCallNotifyOpShortageList,
    stationIO,
    verifyMobile
}





