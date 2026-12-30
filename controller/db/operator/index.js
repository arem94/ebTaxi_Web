var sql = require('mssql');
const { currentUser } = require('../../../config/basic');
const basic = require('../../../config/basic');
const { config } = require('../../../config/path');
const InputHelper = require('../../../helper/InputHelper');
const { FgWhite } = require('../../../helper/log');
const log = require('../../../helper/log');
const geoHelper = require('../../../helper/geoHelper');
const { execProcedures, executeScript } = require('../../../scripts/migrateSQL');
const sms = require('../../sms');
const { param } = require('express/lib/request');
const voip = require('../../voip');
const { default: axios } = require('axios');
const connections = require('../../../config/sqlConnections')
const cache = {};
const fs = require('fs');
const path = require('path');
const { findTariff, findSt, filterTariff, KEY_PHONE } = require('../trip');

function loadQuery(fileName) {

    if (!cache[fileName]) {
        cache[fileName] = fs.readFileSync(
            path.join(__dirname, './queries', fileName),
            'utf8'
        );
    }

    return cache[fileName];
}

function checkApp(params, callback, error) {
    new sql.Request()
        .input('appVersion', sql.Int, params.appVersion)
        .input('osType', sql.NVarChar(10), params.osType)
        .input('osVersion', sql.Int, params.osVersion)
        .execute('Node_Api_Customer_Check_App', function (err, recordsets) {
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

function checkUser(params, callback, error) {
    if (params.userCode == 0 || !params.userCode) {
        return error('یوز اشتباه است');
    }
    new sql.Request()
        .input('userCode', sql.Int, params.userCode)
        .input('phoneNumber', sql.VarChar(11), params.phoneNumber)
        .input('deviceId', sql.NVarChar(100), params.deviceId)
        .execute('Node_Api_Customer_Check_User', function (err, recordsets) {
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

function login(params, callback, error) {

    new sql.Request()
        .input('username', sql.NVarChar, params.username)
        .input('password', sql.NVarChar, params.password)
        .input('appVersion', sql.Int, params.appVersion)
        .input('packageName', sql.NVarChar(100), params.packageName)
        .input('isUsedVPN', sql.TinyInt, params.isUsedVPN)
        .input('deviceId', sql.NVarChar(100), params.deviceId)
        .execute('Node_Api_Operator_Login', async function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            var loginResult = recordsets?.recordset[0]

            var blockedApps = await BlockedApps(params?.packageName, params.username);
            var queueList = await GetQueueList(loginResult?.userCode);
            var result = {
                ...loginResult,
                blockedApps: blockedApps,
                queueList: queueList
            }


            callback(result);

        });
}



async function GetQueueList(opCode) {
    try {
        var res = await new sql.Request()
            .input('opCode', sql.Int, opCode)
            .execute('Node_Api_Operator_QueueList')

        return res.recordset
    } catch (e) {

    }
}
async function BlockedApps(packageName, username) {
    try {
        var res = await new sql.Request()
            .input('packageName', sql.NVarChar, packageName)
            .input('username', sql.NVarChar, username)
            .execute('Node_Api_Operator_BlockedApps')
        return res.recordset
    } catch (e) {

    }
}

function getCallerId(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic.currentUser.opCode)
        .execute('Node_Api_Operator_LastCallerId', function (err, recordsets) {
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


function getCurrentAddress(params, callback, error) {
    new sql.Request()
        .input('telNo', sql.NVarChar, params.telNo)
        .execute('Node_Api_Operator_CurrentAddress', function (err, recordsets) {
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

function getCurrentDestAddress(params, callback, error) {
    new sql.Request()
        .input('telNo', sql.NVarChar, params.telNo)
        .execute('Node_Api_Operator_CurrentDestAddress', function (err, recordsets) {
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
function getCurrentMobile(params, callback, error) {
    new sql.Request()
        .input('telNo', sql.NVarChar, params.telNo)
        .execute('Node_Api_Operator_CurrentMobile', function (err, recordsets) {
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

function tripSearch(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic.currentUser.opCode)
        .input('mobile', sql.NVarChar, params.mobile)
        .input('custName', sql.NVarChar, params.custName)
        .input('custAddr', sql.NVarChar, params.custAddr)
        .input('taxiCode', sql.Int, params.taxiCode)
        .input('stCode', sql.Int, params.stCode)
        .input('custCode', sql.Int, params.custCode)
        .input('callDate', sql.NVarChar, params.callDate)
        .input('fromTime', sql.NVarChar, params.fromTime)
        .input('toTime', sql.NVarChar, params.toTime)
        .input('tripCode', sql.Int, params.tripCode)
        .input('onlyMyForm', sql.Int, params.onlyMyForm)
        .input('notFinished', sql.Int, params.notFinished)
        .execute('Node_Api_Operator_Trip_Search', function (err, recordsets) {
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

function getCustInfo(params, callback, error) {
    new sql.Request()
        .input('telNo', sql.NVarChar, params.telNo)
        .execute('Node_Api_Operator_CustInfo', function (err, recordsets) {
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
        .input('opCode', sql.Int, params?.opCode)
        .input('tripCode', sql.Int, params?.tripCode)
        .execute('Node_Api_Operator_Trip_Details', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            var result = recordsets.recordset[0]
            getTripAddress(params, (r) => {
                result = { ...result, addresses: r }
                callback(result);
            }, err => {
                error(err);

            })
        });
}
function getTripDetailsV2(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, params?.opCode)
        .input('tripCode', sql.Int, params?.tripCode)
        .input('callResultId', sql.Int, params?.callResultId)
        .execute('Node_Api_Operator_Trip_Details_V2', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            var result = recordsets.recordset[0]
            getTripAddress(params, (r) => {
                result = { ...result, addresses: r }
                callback(result);
            }, err => {
                error(err);

            })
        });
}
function getTripAddress(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, params?.opCode)
        .input('tripCode', sql.Int, params?.tripCode)
        .execute('Node_Api_Operator_Trip_Addresses', function (err, recordsets) {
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

function getTripNotSt(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .execute('Node_Api_Operator_Trip_NotStation', function (err, recordsets) {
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

function insertNewTrip(params, callback, error) {
    var opCode = basic?.currentUser?.opCode
    normalizedAddress(params?.ostAddr, normalAddress => {
        findAddressLocation(80, params?.dst1Addr, findStByAIDest => {
            findAddressLocation(90, params?.ostAddr, findStByAI => {
                if (findStByAI == null)
                    findAddressLocation(80, params?.ostAddr, findStByAI => {
                        insertNewTrip2(params, normalAddress, opCode, findStByAI, findStByAIDest, callback, error)
                    })
                else
                    insertNewTrip2(params, normalAddress, opCode, findStByAI, findStByAIDest, callback, error)
            })
        })
    })
}

function insertNewTrip2(params, normalAddress, opCode, findStByAI, findStByAIDest, callback, error) {
    new sql.Request()
        .input('tel', sql.NVarChar, params?.tel)
        .input('mobile', sql.NVarChar, params?.mobile)
        .input('custName', sql.NVarChar, params?.custName)
        .input('custAddr', sql.NVarChar, params?.custAddr)
        .input('tripType', sql.TinyInt, params?.tripType)
        .input('freeRoute', sql.TinyInt, params?.freeRoute)
        .input('stopTime', sql.Int, params?.stopTime)
        .input('payType', sql.Int, params?.payType)
        .input('carType', sql.Int, params?.carType)
        .input('ostCode', sql.Int, params?.ostCode)
        .input('ostAddr', sql.NVarChar, params?.ostAddr)
        .input('dst1Code', sql.Int, params?.dst1Code)
        .input('dst1Addr', sql.NVarChar, params?.dst1Addr)
        .input('dst2Code', sql.Int, params?.dst2Code)
        .input('dst2Addr', sql.NVarChar, params?.dst2Addr)

        .input('price', sql.Numeric, params?.price)
        .input('tripCount', sql.Int, params?.tripCount)
        .input('permanentDesc', sql.NVarChar, params?.pDesc)
        .input('desc', sql.NVarChar, params?.desc)
        .input('voipId', sql.NVarChar, params?.voipId)
        .input('minFare', sql.Int, params?.minFare)
        .input('extraFare', sql.Int, params?.extraFare)

        .input('backToOrigin', sql.TinyInt, params?.backToOrigin)
        .input('extraPassenger', sql.Int, params?.extraPassenger)
        .input('extraLoad', sql.Int, params?.extraLoad)
        .input('mapDistance1', sql.Int, params?.mapDistance1)
        .input('mapDistance2', sql.Int, params?.mapDistance2)
        .input('extraKm', sql.Int, params?.extraKm)
        .input('taxiCode', sql.NVarChar, params?.taxiCode)
        .input('force', sql.TinyInt, params?.force)
        .input('opCode', sql.Int, opCode)
        .input('gender', sql.Int, params?.gender)
        .input('accessibilities', sql.NVarChar, params?.accessibilities)
        .input('accessibilitiesStr', sql.NVarChar, params?.accessibilitiesStr)

        .input('discountMaxPrice', sql.Int, params?.discountMaxPrice)
        .input('discountPercent', sql.BigInt, params?.discountPercent)
        .input('discountCode', sql.BigInt, params?.discountCode)
        .input('moshCode', sql.Int, params?.moshCode)
        .input('oLat', sql.Numeric(18, 6), 0)
        .input('oLng', sql.Numeric(18, 6), 0)
        .input('findStByAI', sql.Int, findStByAI)
        .input('oAddressName', sql.NVarChar, normalAddress?.streetName)
        .input('oAddressNumber', sql.Int, normalAddress?.streetNumber)


        .execute('Node_Api_Operator_Trip_Insert', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            var result = recordsets.recordset[0]
            if (result?.taxiCode)
                if (result?.smsMsg) {
                    sms.sendMessage(result?.smsMsg, result?.receptor)
                } else {
                    sms.sendTemplate(
                        result?.template
                        , result?.token1
                        , result?.token2
                        , result?.token3
                        , result?.receptor
                        , result?.token20)
                }

            result = {
                msg: result.msg,
                status: result.status,
                tripCode: result.tripCode
            }

            callback(result);

        });
}

function findAddressLocation(percent, address, response) {
    axios.post("http://localhost:8000/match_address", {
        address: address,
        threshold: percent
    }).then((res) => {
        // console.log(res?.data)

        response(res?.data?.zone_code)
    }).catch(err => {
        // console.log(err)
        response(null)
    })
}
function normalizedAddress(address, response) {
    axios.post("http://localhost:8000/address/normalized", {
        address: address
    }).then((res) => {
        // console.log(res?.data)

        response(res?.data)
    }).catch(err => {
        // console.log(err)
        response(null)
    })
}


function cancelTrip(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('voipId', sql.NVarChar, params.voipId)
        .input('tripCode', sql.Int, params.tripCode)
        .execute('Node_Api_Operator_Trip_Cancel', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            var drvMobile
            if (recordsets?.recordset)
                drvMobile = recordsets?.recordset[0]?.drvMobile;
            if (drvMobile)
                voip.callIVR(drvMobile, voip.DRV_SRVC_CANCEL)

            callback();
        });
}

function getTripNotStCount(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .execute('Node_Api_Operator_Trip_NotStationCount', function (err, recordsets) {
            if (err) {
                console.log(err)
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

function getStationDetails(params, callback, error) {
    new sql.Request()
        .input('stCode', sql.Int, params.stCode)
        .execute('Node_Api_Operator_Station_Details', function (err, recordsets) {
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

function getChartInfo(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .execute('Node_Api_Operator_Report_Chart', function (err, recordsets) {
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

function getTripVoice(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('tripCode', sql.Int, params?.tripCode)
        .execute('Node_Api_Operator_Trip_Voice', function (err, recordsets) {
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
function getSummeryReport(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .execute('Node_Api_Operator_Report_Summery', function (err, recordsets) {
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
function getComplaint(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('tripCode', sql.Int, params.tripCode)
        .execute('Node_Api_Operator_ComplaintView', function (err, recordsets) {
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

function getComplaintTypes(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('tripCode', sql.Int, params.opCode)
        .execute('Node_Api_Operator_ComplaintTypes', function (err, recordsets) {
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

function insertComplaint(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('tripCode', sql.Int, params.tripCode)
        .input('complaintDesc', sql.NVarChar(500), params.complaintDesc)
        .input('complaintType', sql.Int, params.complaintType)
        .execute('Node_Api_Operator_ComplaintInsert', function (err, recordsets) {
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

function getNews(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .execute('Node_Api_Operator_News', function (err, recordsets) {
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
function getCities(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .execute('Node_Api_Operator_Cities', function (err, recordsets) {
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


async function getClasses(params, callback, error) {
    const query = loadQuery('vehicle_classes.sql')
    connections()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        // .input('oLat', sql.Int, params?.origin?.lat)
        // .input('oLng', sql.Int, params?.origin?.lng)
        .query(query, function (err, recordsets) {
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

async function getMandatoryQue(userCode) {
    const query = `select mandatoryQue,userSip from ManageTaxi.dbo.Users where user01 = ${userCode}`
    const result = await connections().query(query)
    return result.recordset[0]
}

async function getUnauthorizedQue(userCode) {
    const query = `select unauthorizedQue,userSip from ManageTaxi.dbo.Users where user01 = ${userCode}`
    const result = await connections().query(query)
    return result.recordset[0]
}

async function getTariff(params, callback, error) {
    try {
        console.log(params)

        const st = await findSt(params?.lat, params?.lng)
        var result = await filterTariff(st?.stCode, KEY_PHONE)

        result = result.map(item => {
            return {
                tariffName: item?.tariffName,
                tariffDesc: item?.tariffDesc,
                tariffCode: item?.tariffCode,
                tariffIconUrl: item?.tariffIconUrl,
                isDefault: item?.isDefault
            }
        })
        if (result?.length == 0)
            return error("سرویس دهی در این محدوده امکان پذیر نمیباشد")
        callback(result);
    } catch (e) {
        console.log(e)
        error("خطای رخ داده است" + e)
    }

}

function getCallLogs(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .execute('Node_Api_Operator_CallLogs', function (err, recordsets) {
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

function getStationStatus(params, callback, error) {
    new sql.Request()
        .input('stCode', sql.Int, params.stCode)
        .execute('Node_Api_Operator_Station_Status', function (err, recordsets) {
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

function getStationTurns(params, callback, error) {
    if (!params?.stCode) {
        new sql.Request()
            .input('opCode', sql.Int, basic?.currentUser?.opCode)
            .execute('Node_Api_Operator_Station_Turns', function (err, recordsets) {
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
    } else {
        new sql.Request()
            .input('opCode', sql.Int, basic.currentUser.opCode)
            .input('stCode', sql.Int, params?.stCode)
            .execute('Node_Api_Operator_Turns_View', function (err, recordsets) {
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
}

function removeStTurn(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('stCode', sql.Int, params.stCode)
        .input('taxiCode', sql.Int, params.taxiCode)
        .input('insteadTaxiCode', sql.Int, params.taxiCode)
        .execute('Node_Api_Operator_ChangeStTurn', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback('با موفقیت حذف شد');

        });
}

function getLastTripStation(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('stCode', sql.Int, params?.stCode)
        .execute('Node_Api_Operator_Report_Station_Trip', function (err, recordsets) {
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

function crashReport(params, callback, error) {
    new sql.Request()
        .input('stackTrace', sql.NVarChar, params?.STACK_TRACE)
        .input('message', sql.NVarChar, JSON.stringify(params))
        .input('userCode', sql.Int, params?.CUSTOM_DATA?.opCode)
        .input('packageName', sql.NVarChar, params?.PACKAGE_NAME)
        .input('appVersion', sql.Int, params?.APP_VERSION_CODE)
        .input('osVersion', sql.Int, params?.ANDROID_VERSION)
        .input('brand', sql.NVarChar, params?.BRAND)
        .input('product', sql.NVarChar, params?.PRODUCT)
        .execute('Node_Api_CrashReport', function (err, recordsets) {
            if (err) {
                console.log(err)
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback();
        });
}

function changeStTurn(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('stCode', sql.Int, params.stCode)
        .input('taxiCode', sql.Int, params.taxiCode)
        .input('insteadTaxiCode', sql.Int, params.insteadTaxiCode)
        .execute('Node_Api_Operator_ChangeStTurn', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            if (recordsets.recordset[0].result == 1) {
                callback('با موفقیت به روز شد');

            } else {
                error('خطای در جابجای به وجود امد');

            }
        });
}

function tripFollowUp(params, callback, error) {
    new sql.Request()
        .input('tripCode', sql.Int, params?.tripCode)
        .input('voipId', sql.NVarChar, params?.voipId)
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .execute('Node_Api_Operator_Trip_FollowUp', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback(recordsets?.recordset);
        });
}
function getCallResutlOptions(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .execute('Node_Api_Operator_Call_Result_Options', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback(recordsets?.recordset);
        });
}
function setCallResult(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('voipId', sql.NVarChar, params?.voipId)
        .input('resultCode', sql.Int, params?.resultCode)
        .execute('Node_Api_Operator_Call_Result_Set', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback(recordsets?.recordset[0]);
        });
}

function getCurrentAddress(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('voipId', sql.NVarChar, params?.voipId)
        .input('resultCode', sql.Int, params?.resultCode)
        .execute('Node_Api_Operator_Call_Result_Set', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback(recordsets?.recordset[0]);
        });
}

function getCurrentAddressV2(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('addressType', sql.Int, params?.addressType)
        .input('telNo', sql.NVarChar, params?.custTel)
        .execute('Node_Api_Operator_Cust_Address_List', function (err, recordsets) {
            if (err) {
                console.log(err)
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback(recordsets?.recordset);
        });
}
function getStationList(params, callback, error) {
    const query = loadQuery('station_search.sql');
    connections()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('searchTerm', sql.NVarChar, params?.searchAddress)
        .query(query, function (err, recordsets) {
            if (err) {
                console.log(err)
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback(recordsets?.recordset);
        });
}
async function getSearchAddressType() {
    try {
        var res = await connections().query("select isnull(opSearchAddressType,0) as opSearchAddressType from savabet")
        var result = res?.recordset[0]?.opSearchAddressType
        return result
    } catch {
        return 0
    }
}

function archiveCustAddress(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('caId', sql.Int, params?.caId)
        .execute('Node_Api_Operator_Cust_Address_Archive', function (err, recordsets) {
            if (err) {
                console.log(err)
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback(recordsets?.recordset[0]);
        });
}

function getClassCity(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('classCity', sql.Int, params?.classCity)
        .execute('Node_Api_Operator_ClassCity', function (err, recordsets) {
            if (err) {
                console.log(err)
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback(recordsets?.recordset[0]);
        });
}

function addr2st(params, callback, error) {
    new sql.Request()
        .input('address', sql.NVarChar, params?.address)
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .execute('Node_Api_Operator_Addr2St', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback(recordsets?.recordset);
        });
}
function archiveAddress(params, callback, error) {
    new sql.Request()
        .input('tel', sql.NVarChar(10), params?.tel)
        .input('address', sql.NVarChar(200), params?.address)
        .input('station', sql.Int, params?.station)
        .execute('Node_Api_Operator_Archive_Address', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback();
        });
}

function getReportTimeLine(params, callback, error) {
    new sql.Request()
        .input('fromTime', sql.NVarChar, params.fromTime)
        .input('toTime', sql.NVarChar, params.toTime)
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('stCode', sql.BigInt, params.stCode)
        .input('userCode', sql.Int, basic?.currentUser?.opCode)
        .execute('Node_Api_Operator_Report_TimeLine',
            async function (err, recordsets) {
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

function driverLockList(params, callback, error) {
    new sql.Request()
        .input('smartCode', sql.Int, params?.smartCode)
        .input('driverCode', sql.Int, params?.driverCode)
        .input('desc', sql.Int, params?.desc)
        .execute('Node_Api_Operator_Driver_Lock_List', function (err, recordsets) {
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

function driverLock(params, callback, error) {
    new sql.Request()
        .input('smartCode', sql.Int, params?.smartCode)
        .input('userCode', sql.Int, basic?.currentUser?.opCode)
        .input('desc', sql.NVarChar, params?.desc)
        .input('fromTime', sql.DateTime2, new Date(params?.fromTime))
        .input('toTime', sql.DateTime2, new Date(params?.toTime))
        .execute('Node_Api_Operator_Driver_Lock', function (err, recordsets) {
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

function driverUnlock(params, callback, error) {
    new sql.Request()
        .input('lockCode', sql.Int, params?.lockCode)
        .input('toTime', sql.Int, params?.toTime)
        .input('desc', sql.Int, params?.desc)
        .input('userCode', sql.Int, basic?.currentUser?.opCode)
        .input('archive', sql.Int, params?.archive)
        .execute('Node_Api_Operator_Driver_UnLock', function (err, recordsets) {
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
function getDriverInfo(params, callback, error) {
    new sql.Request()
        // .input('userCode', sql.Int, basic?.currentUser?.opCode)
        .input('driverCode', sql.Int, params?.driverCode)
        .input('carCode', sql.Int, params?.carCode)
        .input('smartCode', sql.Int, params?.smartCode)
        .execute('Node_Api_Operator_Driver_Info', function (err, recordsets) {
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
function addDriverSuggestion(params, callback, error) {
    new sql.Request()
        // .input('userCode', sql.Int, basic?.currentUser?.opCode)
        .input('driverCode', sql.Int, params?.driverCode)
        .input('carCode', sql.Int, params?.carCode)
        .input('smartCode', sql.Int, params?.smartCode)
        .input('suggestion', sql.NVarChar, params?.suggestion)
        .execute('Node_Api_Operator_Driver_Suggestion_Add', function (err, recordsets) {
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
function getDriverTurnOver(params, callback, error) {
    new sql.Request()
        // .input('userCode', sql.Int, basic?.currentUser?.opCode)
        .input('driverCode', sql.Int, params?.driverCode)
        .input('carCode', sql.Int, params?.carCode)
        .input('smartCode', sql.Int, params?.smartCode)
        .execute('Node_Api_Operator_Driver_Turnover', function (err, recordsets) {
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


function supportGet(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .execute('Node_Api_Operator_Support_Get', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback({ available: recordsets.recordsets[0], active: recordsets.recordsets[1] });
        });
}
function supportGetV2(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .execute('Node_Api_Operator_Support_Get_V2', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback({ available: recordsets.recordsets[0], active: recordsets.recordsets[1] });
        });
}

function supportAccept(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('reqCode', sql.Int, params?.reqCode)

        .execute('Node_Api_Operator_Support_Accept', function (err, recordsets) {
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

function addSupportResult(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('resultStatus', sql.Int, params?.resultStatus)
        .input('reqCode', sql.Int, params?.reqCode)
        .execute('Node_Api_Operator_Support_Result', function (err, recordsets) {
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
function addSupport(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('driverCode', sql.Int, params?.driverCode)
        .input('addToList', sql.Int, params?.addToList)
        .execute('Node_Api_Operator_Support_Add', function (err, recordsets) {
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

function getDriverStRegInReport(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('stCode', sql.Int, params?.stCode)
        .input('driverCode', sql.Int, params?.driverCode)
        .execute('Node_Api_Operator_Driver_St_Reg_IN', function (err, recordsets) {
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

function getDriverStRegOutReport(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('stCode', sql.Int, params?.stCode)
        .input('driverCode', sql.Int, params?.driverCode)
        .execute('Node_Api_Operator_Driver_St_Reg_Out', function (err, recordsets) {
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
function getDriverTurnAlarmReport(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('stCode', sql.Int, params?.stCode)
        .execute('Node_Api_Operator_Driver_Turn_Alarm', function (err, recordsets) {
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
function setTripWrongStReport(params, callback, error) {
    new sql.Request()
        .input('opCode', sql.Int, basic?.currentUser?.opCode)
        .input('suggestStCode', sql.Int, params?.suggestStCode)
        .input('tripCode', sql.Int, params?.tripCode)
        .execute('Node_Api_Operator_Trip_Wrong_St', function (err, recordsets) {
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
function getOperatorAccessibility(tariffCode, classCode, callback, error) {
    new sql.Request()
        .input('classCode', sql.Int, classCode)
        .input('tariffCode', sql.Int, tariffCode)
        .execute('Node_Api_Operator_Accessibility', function (err, recordsets) {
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


async function calcPrice(params, callback, error) {

    var [distD1D2, dureD1D2] = [0, 0]
    var [distD2O, dureD2O] = [0, 0]
    var [distOD1, dureOD1] = await findDistanceSt2St(params?.sourceStation, params?.destination1Station)

    if (params?.destination2Station > 0) {
        [distD1D2, dureD1D2] = await findDistanceSt2St(params?.destination1Station, params?.destination2Station)
        if (params?.backToOrigin == 1)
            [distD2O, dureD2O] = await findDistanceSt2St(params?.destination2Station, params?.sourceStation)

    }
    if (params?.backToOrigin == 1)
        [distD2O, dureD2O] = await findDistanceSt2St(params?.destination1Station, params?.sourceStation)


    totalDistance = distOD1 + distD1D2 + distD2O
    totalDuration = dureOD1 + dureD1D2 + dureD2O

    new sql.Request()
        .input("distance1", sql.Int, distOD1)
        .input("distance2", sql.Int, distD1D2)
        .input("distanceLD2O", sql.Int, distD2O)
        .input("duration1", sql.Int, dureOD1)
        .input("duration2", sql.Int, dureD1D2)
        .input("durationLD2O", sql.Int, dureD2O)
        .input("stopTime", sql.Int, params?.stopTime)
        .input("backToOrigin", sql.TinyInt, params?.backToOrigin)
        .input("discountCode", sql.NVarChar, params?.discountCode)
        .input("isDisposal", sql.TinyInt, params?.tripType)
        .input("vehicleType", sql.TinyInt, params?.vehicleType)
        .input("extraKm", sql.Int, params?.extraKm)
        .input("extraPassenger", sql.Int, params?.extraPassenger)
        .input("extraLoad", sql.Int, params?.extraLoad)
        .input("extraDistance", sql.Int, params?.extraDistance)
        .input("extraFare", sql.Int, params?.extraFare)
        .input("cooler", sql.Int, params?.cooler)
        .input("classCar", sql.Int, params?.classCar)
        .input("stCode", sql.Int, params?.sourceStation)
        .input("userCode", sql.Int, params?.userCode)
        // .input('opCode', sql.Int, basic?.currentUser?.opCode)

        .execute('Node_Api_Core_CalcPrice', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback({ ...recordsets.recordset[0], d: recordsets.recordset[0] });
        });
}

function updateSt2StInfo(fromStCode, toStCode, distance, duration) {
    new sql.Request()
        .input('fromStation', sql.Int, fromStCode)
        .input('toStation', sql.Int, toStCode)
        .input('distance', sql.Int, distance)
        .input('duration', sql.Int, duration)
        .execute('Node_Api_Core_St2St_AddDistance')
}

function add2St(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, basic?.currentUser?.opCode)
        .input('companyCode', sql.Int, basic?.currentUser?.companyCode)
        .input('driverCode', sql.Int, params.driverCode)
        .input('stCode', sql.Int, params.stCode)
        .execute('Node_Api_Operator_Station_Add2Turn', function (err, recordsets) {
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


async function findDistanceSt2St(fromStCode, toStCode) {
    //از دیتا بیس چک میشود ایا قبلا مسافت و زمان محاسبه شده است یا خیر
    var res = await new sql.Request()
        .input('fromStCode', sql.Int, fromStCode)
        .input('toStCode', sql.Int, toStCode)
        .execute('Node_Api_Core_St2St_GetDistance');
    res = res.recordset[0]

    var distance = res.distance
    var duration = res.duration

    if (res.fromLat == res.toLat && res.fromLng == res.toLng) return [distance, duration]
    if (distance == 0) {

        var fromLocation =
        {
            lat: res.fromLat,
            lng: res.fromLng
        }
        var toLocation =
        {
            lat: res.toLat,
            lng: res.toLng
        }

        var [distances, durations] = await geoHelper.calcDistance(fromLocation, toLocation)
        if (distances.length > 0) {
            distance = distances[0]
            duration = durations[0]
            updateSt2StInfo(res?.fromStCode, res?.toStCode, distances[0], durations[0])
        } else {
            distance = res.estimateDistance
            duration = res.estimateduration
        }
    }
    return [distance, duration]
}

module.exports = {
    checkApp: checkApp,
    checkUser: checkUser,
    login: login,
    getCustInfo: getCustInfo,
    getCurrentAddress: getCurrentAddress,
    tripSearch: tripSearch,
    getTripNotSt: getTripNotSt,
    getCurrentMobile: getCurrentMobile,
    getCallerId: getCallerId,
    getStationDetails: getStationDetails,
    getStationStatus: getStationStatus,
    getChartInfo: getChartInfo,
    getTripNotStCount: getTripNotStCount,
    getNews: getNews,
    getSummeryReport: getSummeryReport,
    getCallLogs: getCallLogs,
    getComplaint: getComplaint,
    getComplaintTypes: getComplaintTypes,
    insertComplaint: insertComplaint,
    insertNewTrip: insertNewTrip,
    cancelTrip: cancelTrip,
    tripFollowUp: tripFollowUp,
    getStationTurns: getStationTurns,
    changeStTurn: changeStTurn,
    removeStTurn: removeStTurn,
    addr2st: addr2st,
    crashReport: crashReport,
    getTripDetails: getTripDetails,
    getTripDetailsV2: getTripDetailsV2,
    archiveAddress: archiveAddress,
    calcPrice,
    addSupportResult,
    supportGet,
    supportGetV2,
    supportAccept,
    driverUnlock,
    driverLock,
    driverLockList,
    getReportTimeLine,
    getDriverInfo,
    getDriverTurnOver,
    addDriverSuggestion,
    addSupport,
    getDriverStRegInReport,
    getDriverStRegOutReport,
    getDriverTurnAlarmReport,
    getCurrentDestAddress,
    getLastTripStation,
    add2St,
    getOperatorAccessibility,
    setTripWrongStReport,
    getCities,
    getClasses,
    getTripVoice,
    getCallResutlOptions,
    setCallResult,
    getCurrentAddressV2,
    getClassCity,
    archiveCustAddress,
    getStationList,
    getSearchAddressType,
    getTariff,
    getMandatoryQue,
    getUnauthorizedQue
}