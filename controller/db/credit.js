
var sql = require('mssql');
const basic = require('../../config/basic');
const { config } = require('../../config/path');
const { notifyStatus } = require('../SepPayment');

function setAcceptPayment(paymentUUID, trackingCode) {
    new sql.Request()
        .input("paymentUUID", sql.UniqueIdentifier, paymentUUID)
        .input("trackingCode", sql.NVarChar(100), trackingCode)
        .execute("Node_Api_Core_Payment_Direct_Notify", function (err, recordsets) {
            if (err) {
                console.log(err)
                return
            }
        });
}

function setAcceptPaymentSep(refNum, resNum, status, statusStr, callBack, error) {
    new sql.Request()
        .input("resNum", sql.UniqueIdentifier, resNum)
        .input("refNum", sql.NVarChar(100), refNum)
        .input("status", sql.NVarChar(100), status)
        .input("statusStr", sql.NVarChar(100), statusStr)
        .execute("Node_Api_Core_Payment_Sep_Notify", function (err, recordsets) {
            if (err) {
                return error(err, 0)
            }
            switch (recordsets.recordset[0].status) {
                case 1:
                    callBack(recordsets.recordset[0].amount)
                    break;
                case 0:
                    error('تراکنش نامعتبر', -1)
                    break;
                default:
                    error(notifyStatus(status), status)
                    break
            }
        });
}
function setAcceptPaymentSepPG(refNum, resNum, status, statusStr, traceNo, securePan, hashedCardNumber, amount, callBack, error) {
    new sql.Request()
        .input("resNum", sql.UniqueIdentifier, resNum)
        .input("refNum", sql.NVarChar(100), refNum)
        .input("status", sql.NVarChar(100), status)
        .input("statusStr", sql.NVarChar(100), statusStr)
        .input("traceNo", sql.NVarChar(100), traceNo)
        .input("securePan", sql.NVarChar(100), securePan)
        .input("hashedCardNumber", sql.NVarChar(100), hashedCardNumber)
        .input("amount", sql.NVarChar(100), amount)
        .execute("Node_Api_Core_Payment_Sep_PG_Notify", function (err, recordsets) {
            if (err) {
                return error(err, 0)
            }
            switch (recordsets.recordset[0].status) {
                case 1:
                    callBack(recordsets.recordset[0].amount)
                    break;
                case 0:
                    error('تراکنش نامعتبر', -1)
                    break;
                default:
                    error(notifyStatus(status), status)
                    break
            }
        });
}



function setAcceptPaymentMPP(refNum, resNum, status, statusStr, terminalId, amount, callBack, error) {

    new sql.Request()
        .input("resNum", sql.NVarChar(100), resNum)
        .input("refNum", sql.NVarChar(100), refNum)
        .input("status", sql.NVarChar(100), status)
        .input("statusStr", sql.NVarChar(100), statusStr)
        .input("terminalId", sql.NVarChar(100), terminalId)
        .input("amount", sql.NVarChar(100), amount)
        .execute("Node_Api_Core_Payment_MPP_Notify", function (err, recordsets) {
            if (err) {
                console.log(err)

                return error(err, 0)
            }
            switch (recordsets.recordset[0].status) {
                case 1:
                    callBack(recordsets.recordset[0].amount)
                    break;
                case 0:
                    error('تراکنش نامعتبر', -1)
                    break;
                default:
                    error(notifyStatus(status), status)
                    break
            }
        });
}
function setDonePaymentSep(resNum, callBack) {
    new sql.Request()
        .input("resNum", sql.UniqueIdentifier, resNum)
        .execute("Node_Api_Core_Payment_Sep_Done");
}

module.exports = {
    setAcceptPayment: setAcceptPayment,
    setAcceptPaymentSep: setAcceptPaymentSep,
    setAcceptPaymentSepPG: setAcceptPaymentSepPG,
    setDonePaymentSep: setDonePaymentSep,
    setAcceptPaymentMPP: setAcceptPaymentMPP
}

