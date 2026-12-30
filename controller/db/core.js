var sql = require('mssql');
const basic = require('../../config/basic');
const { config } = require('../../config/path');

function getDriverMessageNotSend(params, callback, error) {
    new sql.Request()
        .execute('Node_Api_Core_Driver_Message_Get', function (err, recordsets) {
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
function getAutoAcceptList(params, callback, error) {
    new sql.Request()
        .execute('Node_Api_Core_Driver_AutoAccept', function (err, recordsets) {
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
function getCustomerMessageNotSend(params, callback, error) {
    new sql.Request()
        .execute('Node_Api_Core_Customer_Message_Get', function (err, recordsets) {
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

function setMsgDeliver(msgId) {
    new sql.Request()
        .input("msgId", sql.Int, msgId)
        .execute('Node_Api_Core_Set_Message_Deliver');
}

function sendMessage2Room(roomCode, userCode, msg, chanel, callback, error) {
    new sql.Request()
        .input("roomCode", sql.NVarChar(100), roomCode)
        .input("userCode", sql.Int, userCode)
        .input("msg", sql.NVarChar(500), msg)
        .input("chanel", sql.NVarChar(50), chanel)
        .execute("Node_Api_Core_Chat_Send", function (err, recordsets) {
            if (err) {
                try {
                    error(
                        err.originalError
                    );
                } catch (e) {
                    error(e);
                }
                return;
            }

            var result = recordsets.recordsets[1];
            callback(result)
        });
}

function getMessagesRoom(roomCode, userCode, chanel, lastMsgNum, callback, error) {
    new sql.Request()
        .input("roomCode", sql.NVarChar(100), roomCode)
        .input("userCode", sql.Int, userCode)
        .input("lastMsgNum", sql.Int, lastMsgNum)
        .input("chanel", sql.NVarChar(50), chanel)
        .execute("Node_Api_Core_Chat_List", function (err, recordsets) {
            if (err) {
                try {
                    error(
                        err.originalError
                    );
                } catch (e) {
                    error(e);
                }
                return;
            }

            var result = recordsets.recordset;
            callback(result)

        });
}

function getChatRoomList(userCode, chanel, searchTerm, callback, error) {
    new sql.Request()
        .input("userCode", sql.Int, userCode)
        .input("searchTerm", sql.NVarChar(50), searchTerm)
        .input("chanel", sql.NVarChar(50), chanel)
        .execute("Node_Api_Core_Chat_Room_List", function (err, recordsets) {
            if (err) {
                try {
                    error(
                        err.originalError
                    );
                } catch (e) {
                    error(e);
                }
                return;
            }

            var result = recordsets.recordset;
            callback(result)

        });
}

function createDriverSupportRoom(userCode, driverCode, smartCode, lineCode, callback, error) {
    new sql.Request()
        .input("userCode", sql.Int, userCode)
        .input("driverCode", sql.Int, driverCode)
        .input("smartCode", sql.Int, smartCode)
        .input("lineCode", sql.Int, lineCode)
        .execute("Node_Api_Core_Chat_DriverSupport_Create", function (err, recordsets) {
            if (err) {
                try {
                    error(
                        err.originalError
                    );
                } catch (e) {
                    error(e);
                }
                return;
            }

            var result = recordsets.recordset;
            callback(result)

        });
}




function getOutputCallList(callback, error) {
    new sql.Request()
        .execute("Node_Api_Core_Output_Call_List", function (err, recordsets) {
            if (err) {
                try {
                    error(
                        err.originalError
                    );
                } catch (e) {
                    error(e);
                }
                return;
            }
            var result = recordsets.recordset;
            callback(result)
        });
}

function getSmsList(callback, error) {
    new sql.Request()
        .execute("Node_Api_Core_Sms_List", function (err, recordsets) {
            if (err) {
                console.log()
                try {
                    error(
                        err.originalError
                    );
                } catch (e) {
                    error(e);
                }
                return;
            }
            var result = recordsets.recordset;
            callback(result)
        });
}

function getTripNotifyWaiting(callback, error) {
    new sql.Request()
        .execute("Node_Api_Core_Trip_Notify_Waiting", function (err, recordsets) {
            if (err) {
                try {
                    error(
                        err.originalError
                    );
                } catch (e) {
                    error(e);
                }
                return;
            }
            var result = recordsets.recordset;
            callback(result)
        });
}
function addConnectionLog(code, socketId, status, chanel) {
    new sql.Request()
        .input("code", sql.Int, code)
        .input("socketId", sql.NVarChar(100), socketId)
        .input("status", sql.Int, status)
        .input("chanel", sql.NVarChar(50), chanel)
        .execute("Node_Api_Core_Connection_Log", function (err, recordsets) {

        });
}






module.exports = {
    getDriverMessageNotSend: getDriverMessageNotSend,
    getCustomerMessageNotSend: getCustomerMessageNotSend,
    setMsgDeliver: setMsgDeliver,
    getMessagesRoom: getMessagesRoom,
    sendMessage2Room: sendMessage2Room,
    addConnectionLog: addConnectionLog,
    getSmsList: getSmsList,
    createDriverSupportRoom: createDriverSupportRoom,
    getChatRoomList: getChatRoomList,
    getAutoAcceptList,
    getTripNotifyWaiting,
    getOutputCallList

}


