var sql = require('mssql');
const driverDB = require('../driversV3');
const basic = require('../../../config/basic');
const { sendMessage, sendSmsVerify } = require('../../sms');
const { default: axios } = require('axios');
const geography = require('../../geography');
const { yyyymmdd, hhmmss, yyyymmddhhmm } = require('../../../helper/dateHelper');
const moment = require('moment');
const fs = require('fs');
const path = require('path');
const voip = require('../../voip');
const { tripProcessing } = require('../tripInsert');
const { removeSession } = require('../../../helper/authentication');
const { normalizePersianChar } = require('../../../helper/normalizer');
const connections = require('../../../config/sqlConnections');
const { getTariff, updateTariff } = require('../basic');


const cache = {};

function loadQuery(fileName) {

    if (!cache[fileName]) {
        cache[fileName] = fs.readFileSync(
            path.join(__dirname, './queries', fileName),
            'utf8'
        );
    }

    return cache[fileName];
}

function login(params, callback, error) {

    new sql.Request()
        .input('username', sql.NVarChar(50), params.username)
        .input('password', sql.NVarChar(500), params.password)
        .input('ipv4', sql.NVarChar(500), params.ipv4)
        .input('userAgent', sql.NVarChar(500), params.userAgent)
        .execute('Node_Api_Panel_Login', async function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            var result = recordsets.recordset[0]
            var status = result.status


            switch (status) {
                case -1:
                    error(result.msg);
                    break;
                case 1:
                    callback({ twoStepVerify: false, moreInfo: JSON.parse(result.moreInfo) });
                    break;
                case 2:
                    sendSmsVerify(result?.verifyCode, result?.mobile)
                    callback({ twoStepVerify: true, ttl: result.allowReqAfterSec, mobileHashed: result.mobileHashed })
                    break;
                default:
                    error('خطایی تعریف نشده رخ داده است لطفا با پشتیبانی تماس بگیرید');
                    break
            }
        });
}


function verify(params, callback, error) {

    new sql.Request()
        .input('username', sql.NVarChar(50), params.username)
        .input('password', sql.NVarChar(50), params.password)
        .input('verifyCode', sql.NVarChar(10), params.verifyCode)
        .input('ipv4', sql.NVarChar(500), params.ipv4)
        .input('userAgent', sql.NVarChar(500), params.userAgent)
        .execute('Node_Api_Panel_Verify', function (err, recordsets) {
            // ... error checks
            if (err) {
                return error('خطایی در پردازش داده ها رخ داده است', err.originalError);
            }


            var status = recordsets.recordset[0].status
            var result = recordsets.recordset[0]

            if (status == 1) {
                callback(JSON.parse(result.moreInfo));
            }
            else {
                return error(result.msg, null);
            }
        });
}

function driverSignOut(params, callback, error) {
    new sql.Request()
        .input('ownerCode', sql.BigInt, params.drvCarCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('natCode', sql.VarChar, params.natCode)
        .execute('Node_Api_Panel_Driver_Sign_Out', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            var result = recordsets.recordset[0]
            callback(result);
            if (result?.status == 1) {
                if (result?.driverCode > 0) {
                    var token = '*' + process.env.PORT + 'refreshToken:driver-' + result?.driverCode + '*'
                    removeSession(token, () => { }, () => { })
                }
            }

        });
}

function getDrivers(params, callback, error) {
    new sql.Request()
        .input('smartCode', sql.Int, params.smartCode)
        .input('natCode', sql.NVarChar(10), params.natCode)
        .input('lastName', sql.NVarChar(50), params.lastName)
        .input('firstName', sql.NVarChar(50), params.firstName)
        .input('phoneNumber', sql.NVarChar(11), params.phoneNumber)
        .input('companyCode', sql.Int, params._companyCode)
        .input('lineCode', sql.Int, params._lineCode)
        .input('userCode', sql.Int, params._userCode)
        .input('offset', sql.Int, params.offset)
        .execute('Node_Api_Panel_Drivers', function (err, recordsets) {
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



async function addUser(params, callback, error) {
    const res = await connections()
        .input('fullName', sql.NVarChar(50), params.fullName)
        .input('password', sql.NVarChar(500), params.password)
        .input('username', sql.NVarChar(50), params.username)
        .input('natCode', sql.NVarChar(10), params.natCode)
        .input('mobile', sql.NVarChar(15), params.mobile)
        .input('tel', sql.NVarChar(30), params.tel)
        .input('address', sql.NVarChar(150), params.address)
        .input('uid', sql.Int, params.uid)
        .input('twoStepVerify', sql.TinyInt, params.twoStepVerify)
        .input('isArchive', sql.TinyInt, params.isArchive)
        .input('sheba', sql.NVarChar, params.sheba)
        .input('enablePanel', sql.Bit, params.enablePanel)
        .input('relation', sql.NVarChar(50), params.relation)
        .input('companyCode', sql.Int, params.companyCode)
        .input('lineCode', sql.Int, params.lineCode)
        .input('defStCode', sql.Int, params.defStCode)
        .input('userCode', sql.Int, params._userCode)
        .input('ipFilter', sql.NVarChar(500), params.ipFilter)
        .input('passSip', sql.NVarChar(100), params.passSip)
        .input('userSip', sql.NVarChar(100), params.userSip)
        .input('oldUserCode', sql.Int, params.oldUserCode)
        .execute('Node_Api_Panel_User_Insert', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            if (recordsets.recordset[0]?.status == 1)
                callback(recordsets.recordset[0]);
            else
                error(recordsets.recordset[0]?.msg);

        });
}

function removeUser(params, callback, error) {
    new sql.Request()

        .input('uid', sql.Int, params.uid)
        .execute('Node_Api_Panel_User_Delete', function (err, recordsets) {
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

function updateGroup(params, callback, error) {

    new sql.Request()
        .input('groupName', sql.NVarChar(200), params.groupName)
        .input('accessLevel', sql.NVarChar(2000), params.accessLevel)
        .input('gId', sql.Int, params.gId)
        .input('companyCode', sql.Int, params.companyCode)
        .execute('Node_Api_Panel_Group_Insert', function (err, recordsets) {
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
function addDriver(params, callback, error) {
    new sql.Request()
        .input('smartCode', sql.Int, params.smartCode)
        .input('firstName', sql.NVarChar(50), params.firstName)
        .input('lastName', sql.NVarChar(50), params.lastName)
        .input('fatherName', sql.NVarChar(50), params.fatherName)
        .input('birthDate', sql.DateTime2(7), params.birthDate)
        .input('birthCert', sql.NVarChar(10), params.birthCert)
        .input('natCode', sql.NVarChar(10), params.natCode)
        .input('birthPlace', sql.NVarChar(50), params.birthPlace)
        .input('education', sql.Int, params.education)
        .input('mobile', sql.NVarChar(15), params.mobile)
        .input('tel', sql.NVarChar(30), params.tel)
        .input('gender', sql.SmallInt, params.gender)
        .input('married', sql.TinyInt, params.married)
        .input('addr', sql.NVarChar(150), params.addr)
        .input('zipCode', sql.NVarChar(10), params.zipCode)
        .input('bankName', sql.NVarChar(20), params.bankName)
        .input('bankAccNum', sql.NVarChar(20), params.bankAccNum)
        .input('bankIBAN', sql.NVarChar(30), params.bankIBAN)
        .input('bankCardNum', sql.NVarChar(16), params.bankCardNum)
        .input('dutyStatus', sql.TinyInt, params.dutyStatus)
        .input('dutyCardNum', sql.NVarChar(30), params.dutyCardNum)
        .input('dutyEndDate', sql.DateTime2(7), params.dutyEndDate)
        .input('dutyIsaar', sql.NVarChar(50), params.dutyIsaar)
        .input('dutyIsaarPercent', sql.Int, params.dutyIsaarPercent)
        .input('dlNum', sql.NVarChar(50), params.dlNum)
        .input('dlIssueDate', sql.NVarChar(50), params.dlIssueDate)
        .input('dlPlace', sql.NVarChar(50), params.dlPlace)
        .input('dlDuration', sql.TinyInt, params.dlDuration)
        .input('dlHearing', sql.TinyInt, params.dlHearing)
        .input('dlGlasses', sql.TinyInt, params.dlGlasses)
        .input('RFID', sql.VarChar(20), params.RFID)
        .execute('Node_Api_Panel_Driver_Insert', function (err, recordsets) {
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

function deleteDriver(params, callback, error) {
    new sql.Request()
        .input('smartCode', sql.Int, params.smartCode)
        .execute('Node_Api_Panel_Driver_Delete', function (err, recordsets) {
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

function deleteGroup(params, callback, error) {
    new sql.Request()
        .input('groupCode', sql.Int, params.groupCode)
        .execute('Node_Api_Panel_Group_Delete', function (err, recordsets) {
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


function getCarBasic(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .execute('Node_Api_Panel_Car_BasicData', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            var result = {
                carLines: recordsets.recordsets[0],
                queues: recordsets.recordsets[1],
                carTypes: recordsets.recordsets[2],
                carClasses: recordsets.recordsets[3]
            }
            callback(result);
        });
}

async function getBasicInfo(userCode) {
    const query = loadQuery('basic_info.sql')
    var result = await new connections()
        .input('userCode', sql.Int, userCode)
        .query(query)
    return result.recordset[0];
}


function getCars(params, callback, error) {
    new sql.Request()
        .input('offset', sql.Int, params.offset)
        .input('pageSize', sql.Int, params.pageSize)
        .input('p2', sql.Int, params.p2)
        .input('p3', sql.Int, params.p3)
        .input('ph', sql.NChar(1), params.ph)
        .input('natCode', sql.NVarChar(10), params.natCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('toDriverCode', sql.BigInt, params.toDriverCode)
        .input('lineNum', sql.Int, params.lineNum)
        .input('firstName', sql.NVarChar(50), params.firstName)
        .input('lastName', sql.NVarChar(50), params.lastName)
        .input('onlyLocked', sql.TinyInt, params.onlyLocked)
        .input('lineCode', sql.Int, params._lineCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('userCode', sql.Int, params._userCode)
        .input('classCode', sql.Int, params.classCode)
        .input('carType', sql.Int, params.carType)
        .execute('Node_Api_Panel_Cars',
            async function (err, recordsets) {
                if (err) {
                    try {
                        error(err?.originalError?.info);
                    } catch (e) {
                        error(err);
                    }
                    return
                }

                var cars = []
                for (const i in recordsets.recordset) {
                    var car = recordsets.recordset[i]
                    var owner = await getCarOwner(car.carCode, true)
                    var item = { ...car, owners: owner }
                    cars.push(item)
                }

                callback({ list: cars, carCount: recordsets?.recordset[0]?.totalCount });
            });
}
function getPeriodDB(params, callback, error) {
    const query = loadQuery('setting_period_db.sql');

    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .query(query,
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


function getGroups(params, callback, error) {
    new sql.Request()
        .input('companyCode', sql.Int, params._companyCode)
        .input('userCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Groups',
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

function getGroupMembers(params, callback, error) {
    new sql.Request()
        .input('groupCode', sql.Int, params.groupCode)
        .execute('Node_Api_Panel_Group_Members',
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

function deleteMemberFromGroup(params, callback, error) {
    new sql.Request()
        .input('groupCode', sql.Int, params.groupCode)
        .input('userCode', sql.Int, params.userCode)
        .input('reqUserCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Group_Member_Delete',
            async function (err, recordsets) {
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

function insertMemberToGroup(params, callback, error) {
    new sql.Request()
        .input('groupCode', sql.Int, params.groupCode)
        .input('userCode', sql.Int, params.userCode)
        .input('reqUserCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Group_Member_Insert',
            async function (err, recordsets) {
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

async function getQueueList() {
    const query = loadQuery("queues.sql");
    // new sql.Request()
    var result = await connections().query(query)
    return result.recordset
}

function getReportTaximeter(params, callback, error) {
    // new sql.Request()
    connections(params?.period)
        .input('offset', sql.Int, params.offset)
        .input('p2', sql.Int, params.p2)
        .input('p3', sql.Int, params.p3)
        .input('ph', sql.NChar(1), params.ph)
        .input('natCode', sql.NVarChar(10), params.natCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('lineNum', sql.Int, params.lineNum)
        .input('firstName', sql.NVarChar(50), params.firstName)
        .input('lastName', sql.NVarChar(50), params.lastName)
        .input('fromTime', sql.NVarChar(100), params.fromTime)
        .execute('Node_Api_Panel_Report_Taximeter',
            async function (err, recordsets) {
                if (err) {
                    try {
                        error(err?.originalError?.info);
                    } catch (e) {
                        error(e);
                    }
                    return
                }
                callback({
                    list: recordsets.recordset,
                    count: recordsets?.recordset[0]?.totalCount
                });
            });
}

function getReportTimeLine(params, callback, error) {
    connections(params?.period)
        .input('fromTime', sql.NVarChar, params.fromTime)
        .input('toTime', sql.NVarChar, params.toTime)
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('stCode', sql.BigInt, params.stCode)
        .input('userCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Report_TimeLine',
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


function getTurnOverAtTime(params, callback, error) {
    connections(params?.period)
        .input('atTime', sql.NVarChar, params.atTime)
        .input('stCode', sql.BigInt, params.stCode)
        .execute('Node_Api_Panel_Report_TurnOrderAtTime',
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
function getReportVerifyCode(params, callback, error) {
    connections(params?.period)
        .input('userCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Report_Verify_Code',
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
function getRFIDs(params, callback, error) {
    connections(params?.period)
        .input('userCode', sql.Int, params._userCode)
        .input('fromTime', sql.NVarChar, params.fromTime)
        .input('toTime', sql.NVarChar, params.toTime)
        .input('stCode', sql.Int, params.stCode)
        .input('driverCode', sql.Int, params.driverCode)
        .input('offset', sql.Int, params.offset)
        .execute('Node_Api_Panel_Report_IO_RFID',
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

function getReportCountInQue(params, callback, error) {
    connections(params?.period)
        .input('companyCode', sql.Int, params._companyCode)
        .input('userCode', sql.Int, params._userCode)
        .input('stCode', sql.Int, params.stCode)
        .execute('Node_Api_Panel_Report_StCountInQue',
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
function getReportQueIO(params, callback, error) {
    new sql.Request()
        .input('companyCode', sql.Int, params._companyCode)
        .input('userCode', sql.Int, params._userCode)
        .input('lineCode', sql.Int, params._lineCode)
        .input('stCode', sql.Int, params.stCode)
        .input('fromTime', sql.VarChar(100), params.fromTime)
        .input('toTime', sql.NVarChar(100), params.toTime)
        .input('fromCode', sql.Int, params.fromCode)
        .input('toCode', sql.Int, params.toCode)
        .input('offset', sql.Int, params.offset)
        .execute('Node_Api_Panel_IO_Point_ReportInQueCarList',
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

async function getReportCalls(offset, pageSize, persianTitle, params) {
    try {
        const query = loadQuery('report_calls.sql');
        const res = await connections(params?.period)
            .input('userCode', sql.Int, params?._userCode)
            .input('companyCode', sql.Int, params?._companyCode)
            .input('phone', sql.NVarChar, params?.phone)
            .input('opCode', sql.Int, params?.opCode)
            .input('offset', sql.Int, offset * pageSize)
            .input('pageSize', sql.Int, pageSize)
            .input('searchDay', sql.NVarChar, params?.searchDay)
            .input('searchTerm', sql.NVarChar, params?.searchTerm)
            .query(query)

        var result = res?.recordset
        if (persianTitle) {

            const ee = result.map((item) => ({
                "مبدا": item.src,
                "مقصد": item.dst,
                "اپراتور": item.opCode,
                "ساعت تماس": item.startTime,
                "ساعت پاسخ": item.answerTime,
                "ساعت اتمام": item.endTime,
                "طول مکالمه": item?.talkTime,
                "وضعیت": item?.statusStr,
                "نوع تماس": item.callType,
            }));
            return ee;
        } else {
            return result
        }

    } catch (e) {
        console.log(e)
        return [];
    }

}

function getReportDriverTripCount(params, callback, error) {
    const query = loadQuery('report_driver_trip_count.sql');

    connections(params?.period)
        .input('companyCode', sql.Int, params._companyCode)
        .input('userCode', sql.Int, params._userCode)
        .input('lineCode', sql.Int, params.lineCode)
        .input('fromTime', sql.VarChar(100), params.fromTime)
        .input('toTime', sql.NVarChar(100), params.toTime)
        .input('fromCode', sql.Int, params.fromCode)
        .input('toCode', sql.Int, params.toCode)
        .input('fromServiceCount', sql.Int, params.fromTripCount)
        .input('toServiceCount', sql.Int, params.toTripCount)
        .input('offset', sql.Int, params.offset)
        .query(query,
            // .execute('Node_Api_Panel_Report_DriverTripCount',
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

function getReportDriverTripCountNatCode(params, callback, error) {
    const query = loadQuery('report_driver_trip_count_natcode.sql');

    connections(params?.period)
        .input('companyCode', sql.Int, params._companyCode)
        .input('userCode', sql.Int, params._userCode)
        .input('lineCode', sql.Int, params.lineCode)
        .input('fromTime', sql.VarChar(100), params.fromTime)
        .input('toTime', sql.NVarChar(100), params.toTime)
        .input('fromCode', sql.Int, params.fromCode)
        .input('toCode', sql.Int, params.toCode)
        .input('fromServiceCount', sql.Int, params.fromTripCount)
        .input('toServiceCount', sql.Int, params.toTripCount)
        .input('offset', sql.Int, params.offset)
        .query(query,
            // .execute('Node_Api_Panel_Report_DriverTripCount',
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


function getReportTotalTripMonth(params, callback, error) {
    new sql.Request()
        .input('companyCode', sql.Int, params._companyCode)
        .input('userCode', sql.Int, params._userCode)
        .input('lineCode', sql.Int, params.lineCode)
        .input('fromCode', sql.Int, params.fromCode)
        .input('toCode', sql.Int, params.toCode)
        .input('year', sql.Int, params.year)
        .input('offset', sql.Int, params.offset)
        .input('sortDirection', sql.NVarChar, params.sortDirection)
        .input('sortColumn', sql.Int, params.sortColumn)
        .execute('Node_Api_Panel_IO_Point_ReportServiceCountPerMonth',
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

function getReportTotalTripHour(params, callback, error) {
    new sql.Request()
        .input('companyCode', sql.Int, params._companyCode)
        .input('userCode', sql.Int, params._userCode)
        .input('lineCode', sql.Int, params.lineCode)
        .input('stCode', sql.Int, params.stCode)
        .input('date', sql.VarChar(100), params.date)
        .execute('Node_Api_Panel_IO_Point_ReportServiceCountPerHour',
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

function getReportTripCountHourlyChart(params, callback, error) {
    connections(params?.period)
        .input('companyCode', sql.Int, params._companyCode)
        .input('userCode', sql.Int, params._userCode)
        .input('lineCode', sql.Int, params.lineCode)
        .input('stCode', sql.Int, params.stCode)
        .input('fromDate', sql.VarChar(100), params.fromDate)
        .input('toDate', sql.VarChar(100), params.toDate)
        .execute('Node_Api_Panel_Report_Trip_Chart_Hourly',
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

function getReportTripCountDailyChart(params, callback, error) {
    connections(params?.period)
        .input('companyCode', sql.Int, params._companyCode)
        .input('userCode', sql.Int, params._userCode)
        .input('lineCode', sql.Int, params.lineCode)
        .input('stCode', sql.Int, params.stCode)
        .input('fromDate', sql.VarChar(100), params.fromDate)
        .input('toDate', sql.VarChar(100), params.toDate)
        .execute('Node_Api_Panel_Report_Trip_Chart_Daily',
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

function getReportTripCountMonthlyChart(params, callback, error) {
    connections(params?.period)
        .input('companyCode', sql.Int, params._companyCode)
        .input('userCode', sql.Int, params._userCode)
        .input('lineCode', sql.Int, params.lineCode)
        .input('stCode', sql.Int, params.stCode)
        .input('date', sql.Int, params.date)
        .execute('Node_Api_Panel_Report_Trip_Chart_Monthly',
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

function getCarLineAuto(params, callback, error) {
    new sql.Request()
        .input('lineCode', sql.Int, params?.lineCode)
        .input('suggestCode', sql.Int, params?.suggestCode)
        .execute('Node_Api_Panel_Car_Line_Auto',
            async function (err, recordsets) {
                if (err) {
                    try {
                        error(err?.originalError?.info);
                    } catch (e) {
                        error(e);
                    }
                    return
                }

                callback({ driverCode: recordsets.returnValue });
            });
}

function getDriversLocation(params, callback, error) {
    connections(params?.period)
        .input('stCode', sql.Int, params?.stCode)
        .input('driverCode', sql.Int, params?.driverCode)
        .input('active', sql.TinyInt, params?.active)
        .input('inActive', sql.TinyInt, params?.inActive)
        .input('inTrip', sql.TinyInt, params?.inTrip)
        .input('inLine', sql.TinyInt, params?.inLine)
        .input('userCode', sql.Int, params?.userCode)
        .execute('Node_Api_Panel_Report_Drivers_Location',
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

function getDriverRoute(params, callback, error) {
    connections(params?.period)
        .input('driverCode', sql.Int, params?.driverCode)
        .input('startTime', sql.VarChar(100), params?.startTime)
        .input('endTime', sql.VarChar(100), params?.endTime)
        .input('tripCode', sql.Int, params?.tripCode)
        .input('userCode', sql.Int, params?.userCode)
        .execute('Node_Api_Panel_Report_Driver_Route',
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

function getCities(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params?.userCode)
        .execute('Node_Api_Panel_MapCities',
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

function getCarOwnerHistory(params, callback, error) {
    new sql.Request()
        .input('carCode', sql.Int, params.carCode)
        .input('onlyActive', sql.Bit, false)
        .execute('Node_Api_Panel_Car_Owner',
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

function updateCar(params, callback, error) {
    const table = new sql.Table();
    table.columns.add("smartCode", sql.BigInt);
    table.columns.add("firstName", sql.NVarChar(50));
    table.columns.add("lastName", sql.NVarChar(50));
    table.columns.add("natCode", sql.NVarChar(10));
    table.columns.add("mobile", sql.NVarChar(11));
    table.columns.add("fromDate", sql.VarChar(100));
    table.columns.add("toDate", sql.VarChar(100));
    table.columns.add("drvCarCode", sql.Int);
    table.columns.add("type", sql.Int);
    params?.owners?.forEach(owner => {

        table.rows.add(owner.smartCode,
            owner.firstName,
            owner.lastName,
            owner.natCode,
            owner.mobile,
            owner?.fromDate,
            owner?.toDate,
            owner.drvCarCode,
            owner.type);
    });


    new sql.Request()
        .input("carCode", sql.Int, params.carCode)
        .input("p2", sql.Int, params.p2)
        .input("ph", sql.NChar(1), params.ph)
        .input("p3", sql.Int, params.p3)
        .input("pIran", sql.Int, params.pIran)
        .input("chassisNum", sql.NVarChar(30), params.chassisNum)
        .input("vinNum", sql.NVarChar(30), params.vinNum)
        .input("engineNum", sql.NVarChar(30), params.engineNum)
        .input("buildYear", sql.SmallInt, params.buildYear)
        .input("color", sql.NVarChar(25), params.color)
        .input("carType", sql.Int, params.carType)
        .input("classCode", sql.Int, params.classCode)
        .input("oilType", sql.TinyInt, params.oilType)
        .input("insuranceNum", sql.NVarChar(20), params.insuranceNum)
        .input("insuranceDate", sql.VarChar(100), params?.insuranceDate)
        .input("technicalDate", sql.VarChar(100), params?.technicalDate)
        .input("lineCode", sql.Int, params.lineCode)
        .input("driverCode", sql.Int, params.driverCode)
        .input("fromDate", sql.VarChar(100), params?.fromDate)
        .input("toDate", sql.VarChar(100), params?.toDate)
        .input("description", sql.NVarChar(150), params.description)
        .input("queVoip", sql.Int, params.queVoip)
        .input("sipNum", sql.Int, params.sipNum)
        .input("dailyCommission", sql.Numeric(18, 0), params.dailyCommission)
        .input("callPercent", sql.TinyInt, params.callPercent)
        .input("appPercent", sql.TinyInt, params.appPercent)
        .input("callPrice", sql.Numeric(18, 0), params.callPrice)
        .input("appPrice", sql.Numeric(18, 0), params.appPrice)
        .input("trackingPayment", sql.NVarChar(15), params.trackingPayment)
        .input("carPhone", sql.NVarChar(11), params.carPhone)
        .input("deviceId", sql.NVarChar, params.deviceId)
        .input("companyCode", sql.Int, params.companyCode)
        .input("operatorLisenceNum", sql.Int, params.operatorLisenceNum)
        .input("operatorLisenceDate", sql.NVarChar(100), params.operatorLisenceDate)
        .input("owners", table)
        .execute('Node_Api_Panel_Car_Update',
            async function (err, recordsets) {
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


async function getCarOwner(carCode, onlyActive) {

    try {
        var result = await new sql.Request()
            .input('carCode', sql.Int, carCode)
            .input('onlyActive', sql.Bit, onlyActive)
            .execute("Node_Api_Panel_Car_Owner");
    } catch (e) {
        return -1;
    }
    return result?.recordset
}

function getDriverLocks(params, callback, error) {

    new sql.Request()
        .input('smartCode', sql.BigInt, params?.smartCode)
        .input('driverCode', sql.BigInt, params?.driverCode)
        .input('desc', sql.VarChar(100), params?.desc)
        .execute("Node_Api_Panel_Driver_Lock_List", function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return;
            }
            callback(recordsets.recordset);
        });
}

function lockDriver(params, callback, error) {
    new sql.Request()
        .input('smartCode', sql.BigInt, params?.smartCode)
        .input('fromTime', sql.NVarChar(100), params?.fromTime)
        .input('toTime', sql.NVarChar(100), params?.toTime)
        .input('desc', sql.NVarChar(100), params?.desc)
        .input('userCode', sql.Int, params._userCode)
        .execute("Node_Api_Panel_Driver_Lock", function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return;
            }
            callback(recordsets.recordset[0]);
        });
}

function unlockDriver(params, callback, error) {
    new sql.Request()
        .input('lockCode', sql.BigInt, params?.lockCode)
        .input('toTime', sql.NVarChar(100), params?.toTime)
        .input('desc', sql.NVarChar(100), params?.desc)
        .input('userCode', sql.Int, params._userCode)
        .input('archive', sql.TinyInt, params?.archive)
        .execute("Node_Api_Panel_Driver_UnLock", function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return;
            }
            callback(recordsets.recordset[0]);
        });
}

function getReserveList(params, callback, error) {
    new sql.Request()
        .input('name', sql.NVarChar(100), params?.name)
        .input('mobile', sql.NVarChar(11), params?.mobile)
        .input('origin', sql.NVarChar(11), params?.originAddr)
        .input('dest', sql.NVarChar(11), params?.destAddr)
        .input('fromTime', sql.NVarChar(100), params?.fromTime)
        .input('toTime', sql.NVarChar(100), params?.toTime)
        .input('userCode', sql.Int, params._userCode)
        .input('offset', sql.Int, params?.offset)
        .input('showCanceled', sql.Int, params?.showCanceled)
        .input('showAccepted', sql.Int, params?.showAccepted)
        .input('showWaiting', sql.Int, params?.showWaiting)
        .input('orderByDesc', sql.Bit, false)
        .execute("Node_Api_Panel_Trip_Reserve", function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return;
            }
            callback(recordsets.recordset);
        });
}


function getMonitInfo(params, callback, error) {

    Promise.all([getStationTurns(params), getWaitingTrip(params), getAssignedTrip(params), getTripManageInfo(params), getTripManageFixiedBottom(params), getOpCountActive()])
        .then(res => {
            // var waitingTrip = res[1][0]?.filter((item) => item.cancelType == 0)
            // var canceledReq = res[1][0]?.filter((item) => item.cancelType != 0)
            var result = {
                stationTurns: res[0].list,
                inStDriverCount: res[0].count,
                waitingTrip: res[1][0],
                canceledReq: res[4],
                refreshStatus: res[1][1],
                assignedTrip: res[2],
                monitInfo: res[3],
                opActiveCount: res[5]
            }
            callback(result)
        }).catch(err => {
            error(err);
        })
}

var getStationTurns = (params) => {
    return new Promise((resolve, reject) => {
        new sql.Request()
            .input('chanel', sql.Int, params?.channel)
            .input('stCode', sql.Int, params?.stCode)
            .execute('Node_Api_Panel_Station_Turns', function (err, recordsets) {
                // ... error checks
                if (err) {
                    try {
                        reject(err?.originalError?.info);
                    } catch (e) {
                        reject(e);
                    }
                    return
                }
                resolve({ list: recordsets.recordset, count: recordsets.returnValue })
            });
    })
}

// function getStationTurns(params, callback, error) {
//     new sql.Request()
//         .input('chanel', sql.Int, params?.chanel)
//         .input('stCode', sql.Int, params?.stCode)
//         .execute('Node_Api_Panel_Station_Turns', function (err, recordsets) {
//             if (err) {
//                 try {
//                     error(err?.originalError?.info);
//                 } catch (e) {
//                     error(e);
//                 }
//                 return;
//             }
//             callback(recordsets.recordset);
//         });
// }


var getAssignedTrip = (params) => {
    return new Promise((resolve, reject) => {

        new sql.Request()
            .input('chanel', sql.Int, params?.channel)
            .execute('Node_Api_Panel_Trip_Manage_Assigned', function (err, recordsets) {
                // ... error checks
                if (err) {
                    try {
                        reject(err?.originalError?.info);
                    } catch (e) {
                        reject(e);
                    }
                    return
                }
                resolve(recordsets.recordset)
            });
    })
}

var getTripManageInfo = (params) => {
    return new Promise((resolve, reject) => {
        new sql.Request()
            .input('chanel', sql.Int, params?.channel)
            .execute('Node_Api_Panel_Trip_Manage_Info', function (err, recordsets) {
                // ... error checks
                if (err) {
                    try {
                        reject(err?.originalError?.info);
                    } catch (e) {
                        reject(e);
                    }
                    return
                }
                resolve(recordsets.recordset[0])
            });
    })
}


var getWaitingTrip = (params) => {
    return new Promise((resolve, reject) => {
        new sql.Request()
            .input('chanel', sql.Int, params?.channel)
            .execute('Node_Api_Panel_Trip_Manage_Waiting', function (err, recordsets) {
                // ... error checks
                if (err) {
                    try {
                        reject(err?.originalError?.info);
                    } catch (e) {
                        reject(e);
                    }
                    return
                }
                resolve([recordsets.recordset, recordsets.returnValue])
            });
    })
}
var getTripManageFixiedBottom = (params) => {
    return new Promise((resolve, reject) => {
        new sql.Request()
            .input('chanel', sql.Int, params?.channel)
            .execute('Node_Api_Panel_Trip_Manage_FixiedBottom', function (err, recordsets) {
                // ... error checks
                if (err) {
                    try {
                        reject(err?.originalError?.info);
                    } catch (e) {
                        reject(e);
                    }
                    return
                }
                resolve(recordsets.recordset)
            });
    })
}
var getOpCountActive = () => {
    return new Promise((resolve, reject) => {
        axios.get(process.env.VOIP_ADDRESS + "/api/voip/QueueMembersInfo", { timeout: 2000 }).then(res => {
            var sumAvalibale = 0
            res.data[0].map((item_, index) => {
                var item = item_.split(',')
                if (item[2] == '1') {
                    sumAvalibale++;
                }
            })
            resolve(sumAvalibale)
        }).catch(e => {
            // console.log(e)
            resolve(0)
        })
    })
}



function cancelReserve(params, callback, error) {
    new sql.Request()
        .input('uuid', sql.NVarChar(100), params?.uuid)
        .execute("Node_Api_Panel_Trip_Reserve_Cancel", function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return;
            }
            var result = recordsets.recordset[0]

            if (result.drvMob != null)
                sendMessage(result.drvMsg, result.drvMob)
            if (result.custMob != null)
                sendMessage(result.custMsg, result.custMob)
            callback();
        });
}
function acceptReserveTrip(params, callback, error) {
    new sql.Request()
        .input('uuid', sql.NVarChar(100), params?.uuid)
        .input('driverCode', sql.Int, params?.driverCode)
        .input('opCode', sql.Int, params?.opCode)
        .input('desc', sql.NVarChar(500), params?.desc)
        .execute("Node_Api_Panel_Trip_Reserve_Accept", function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return;
            }
            var result = recordsets.recordset[0]
            sendMessage(result.drvMsg, result.drvMob)
            sendMessage(result.custMsg, result.custMob)
            callback();
        });
}

function sendTripFreeAlarm(params, callback, error) {
    new sql.Request()
        .input('tripCode', sql.Int, params.tripCode)
        .execute('Node_Api_Panel_Trip_SendFreeAlarm', function (err, recordsets) {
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
function referral2Driver(params, callback, error) {
    new sql.Request()
        .input('tripCode', sql.Int, params.tripCode)
        .input('driverCode', sql.Int, params.driverCode)
        .execute('Node_Api_Panel_Trip_Referral2Driver', function (err, recordsets) {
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
function tripCopy(params, callback, error) {
    new sql.Request()
        .input('tripCode', sql.Int, params.tripCode)
        .input('userId', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Trip_Copy', function (err, recordsets) {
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




function directCall(userCode, tripCode, callback, error) {

    new sql.Request()
        .input('userCode', sql.Int, userCode)
        .input('tripCode', sql.Int, tripCode)
        .execute('Node_Api_Panel_Trip_Direct_Call', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            axios.post(process.env.VOIP_ADDRESS + '/api/voip/directCall', {
                callerUserId: recordsets.recordset[0].userCode,
                // callerExten: internalNumber,
                callee: recordsets.recordset[0].callTo
            }).then(res => {
                callback(res.data)
            }).catch(err => {
                callback(err)
            })
        });
}

function getDriverAccessibility(params, callback, error) {
    new sql.Request()
        .input("ownerCode", sql.Int, params.ownerCode)
        .execute('Node_Api_Panel_Driver_Accessibility_Get', function (err, recordsets) {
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

function getDriverAccessibilityHistory(params, callback, error) {
    new sql.Request()
        .input("ownerCode", sql.Int, params.ownerCode)
        .input("accessibilityCode", sql.Int, params.accessibilityCode)
        .execute('Node_Api_Panel_Driver_Accessibility_History_Get', function (err, recordsets) {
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


function driverCheck(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.VarChar, params.driverCode)
        .input('tripCode', sql.Int, params.tripCode)
        .input('redirect', sql.Int, params.redirect ? 1 : 0)
        .execute('Node_Api_Panel_Trip_Driver_Check', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            var result = [];
            var driverInfo = recordsets.recordsets[0][0]
            var errors = recordsets.recordsets.slice(1, recordsets.recordsets.length)
            errors = errors.map((item, index) => { return item[0] })
            result = {
                errors,
                driverInfo
            }
            callback(result, recordsets.returnValue);
        });
}

/**
 * 
 * @param {*} driverCode 
 * @param {*} tripCode 
 * @param {*} _userCode 
 * @param {*} callback 
 * @param {*} error 
 */
function tripAssignDriver(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.Int, params?.driverCode)
        .input('tripCode', sql.Int, params?.tripCode)
        .input('userCode', sql.Int, params?._userCode)
        .execute('Node_Api_Panel_Trip_AssignDriver', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            if (recordsets.recordset[0].status == 1)
                driverDB.tripAccept({ ...recordsets.recordset[0], force: 1 }, result => {

                    if (result.status == 0) {
                        var tripCode = recordsets.recordset[0].tripCode
                        var drvMobile = recordsets.recordset[0].drvMobile
                        var voipId = recordsets.recordset[0].voipId

                        if (result?.tripAssignDriverNotify == 1)
                            voip.tripAssignDriverCall(drvMobile, tripCode, voipId, () => { }, () => { })
                        callback({ status: true });
                    } else {
                        error(result.msg)
                    }
                }, error)

            else {
                error(recordsets.recordset[0].msg)
            }
        });

}

function getChannel(params, callback, error) {
    new sql.Request()
        .execute('Node_Api_Panel_Channel_List', function (err, recordsets) {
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
function tripCancelAccept(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('tripCode', sql.Int, params.tripCode)
        .execute('Node_Api_Panel_Trip_Cancel_Accept', function (err, recordsets) {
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

function tripCancelReject(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('tripCode', sql.Int, params.tripCode)
        .execute('Node_Api_Panel_Trip_Cancel_Reject', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info, err?.originalError?.info);
                } catch (e) {
                    error(e.message, e);
                }
                return
            }

            if (recordsets.recordset[0].status) {
                callback(recordsets.recordset[0]);

            } else {
                error(recordsets.recordset[0].msg, recordsets.recordset[0])
            }
        });
}
function return2turn(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('tripCode', sql.Int, params.tripCode)
        .execute('Node_Api_Panel_Driver_Return2Turn', function (err, recordsets) {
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

function getLineTypes(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Line_Types', function (err, recordsets) {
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
function lineCheck(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('lineCode', sql.Int, params.lineCode)
        .execute('Node_Api_Panel_Lines_Check', function (err, recordsets) {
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
function stationCheck(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('stCode', sql.Int, params.stCode)
        .execute('Node_Api_Panel_Station_Check', function (err, recordsets) {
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
function getLines(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('userCompanyCode', sql.Int, params._companyCode)
        .input('lineName', sql.NVarChar, params.lineName)
        .input('lineCode', sql.Int, params.lineCode)
        .input('lineType', sql.Int, params.lineType)
        .input('activeDriverLogin', sql.TinyInt, params.activeDriverLogin)
        .input('closeTripEnable', sql.TinyInt, params.closeTripEnable)
        .input('shareTripEnable', sql.TinyInt, params.shareTripEnable)
        .input('workInStationEnable', sql.TinyInt, params.workInStationEnable)
        .input('telServiceEnable', sql.TinyInt, params.telServiceEnable)
        .execute('Node_Api_Panel_Lines_View', function (err, recordsets) {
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
function updateLine(params, callback, error) {

    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('lineName', sql.NVarChar(100), params?.lineName)
        .input('lineCode', sql.Int, params?.lineCode)
        .input('year_1', sql.Int, params.year_1)
        .input('subscription_1', sql.Numeric(18, 0), params.subscription_1)
        .input('sa_1', sql.Numeric(18, 0), params.sa_1)
        .input('year_2', sql.Int, params.year_2)
        .input('subscription_2', sql.Numeric(18, 0), params.subscription_2)
        .input('sa_2', sql.Numeric(18, 0), params.sa_2)
        .input('lineType', sql.Int, params.lineType)
        .input('activeDriverLogin', sql.TinyInt, params.activeDriverLogin)
        .input('closeTripEnable', sql.TinyInt, params.closeTripEnable)
        .input('shareTripEnable', sql.TinyInt, params.shareTripEnable)
        .input('workInStationEnable', sql.TinyInt, params.workInStationEnable)
        .input('telServiceEnable', sql.TinyInt, params.telServiceEnable)
        .input('companyCode', sql.Int, params.companyCode)
        .input('preCodeDriver', sql.Int, params.preCodeDriver)
        .input('extraFare', sql.Int, params.extraFare)
        .execute('Node_Api_Panel_Lines_Update', function (err, recordsets) {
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

function deleteLine(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('lineCode', sql.Int, params.lineCode)
        .execute('Node_Api_Panel_Lines_Delete', function (err, recordsets) {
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
function getSurveyOptions(params, callback, error) {
    new sql.Request()
        .input('type', sql.TinyInt, params.type)
        .execute('Node_Api_Panel_Survey_Options_View', function (err, recordsets) {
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
function addSurveyOptions(params, callback, error) {
    new sql.Request()
        .input('type', sql.TinyInt, params.type)
        .input('name', sql.NVarChar(50), params.name)
        .input('id', sql.Int, params.id)
        .execute('Node_Api_Panel_Survey_Options_Add', function (err, recordsets) {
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
function deleteSurveyOptions(params, callback, error) {
    new sql.Request()
        .input('id', sql.Int, params.id)
        .execute('Node_Api_Panel_Survey_Options_Delete', function (err, recordsets) {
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
function getSubscribers(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('offset', sql.Int, params.offset)
        .input('sName', sql.NVarChar(50), params.sName)
        .input('sMobile', sql.NVarChar(50), params.sMobile)
        .input('sAddress', sql.NVarChar(50), params.sAddress)
        .input('sId', sql.Int, params.sId)
        .execute('Node_Api_Panel_Subscribers_View', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback({ list: recordsets?.recordset, listCount: recordsets?.recordset[0]?.totalCount });
        });
}
function getCarType(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Car_Types_View', function (err, recordsets) {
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
function addCarType(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('carTypeName', sql.NVarChar(50), params.carTypeName)
        .input('classCode', sql.Int, params.classCode)
        .input('passengerCapacity', sql.Int, params.passengerCapacity)
        .input('carTypeCode', sql.Int, params.carTypeCode)
        .input('degree', sql.Int, params.degree)
        .execute('Node_Api_Panel_Car_Types_Add', function (err, recordsets) {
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
function updateCarType(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('carTypeName', sql.NVarChar(50), params.carTypeName)
        .input('classCode', sql.Int, params.classCode)
        .input('passengerCapacity', sql.Int, params.passengerCapacity)
        .input('carTypeCode', sql.Int, params.carTypeCode)
        .input('degree', sql.Int, params.degree)
        .execute('Node_Api_Panel_Car_Types_Update', function (err, recordsets) {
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
function deleteCarType(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('carTypeCode', sql.Int, params.carTypeCode)
        .execute('Node_Api_Panel_Car_Types_Delete', function (err, recordsets) {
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
function getCarClass(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Car_Class_View', function (err, recordsets) {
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

function getComplaintTypes(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Complaint_Types_View', function (err, recordsets) {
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



function getSettingTariff(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('classCode', sql.Int, params.classCode)
        .input('carType', sql.Int, params.carType)
        .input('fromTime', sql.NVarChar, params.fromTime)
        .input('toTime', sql.NVarChar, params.toTime)
        .input('lineCode', sql.Int, params.lineCode)
        .input('isShowArchive', sql.Int, params.isShowArchive)
        .execute('Node_Api_Panel_Setting_Tariff_View', function (err, recordsets) {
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
async function getSettingTariffV3(params, callback, error) {
    const tariffs = await getTariff(params.fromTime, params.classCode, params.lineCode, params.degree, params.isShowArchive)
    callback(tariffs);

}
function updateSettingTariffV3(params, callback, error) {
    updateTariff(params)
    callback();
}

function getSettingTariffV2(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('classCode', sql.Int, params.classCode)
        .input('degree', sql.Int, params.degree)
        .input('fromTime', sql.NVarChar, params.fromTime)
        .input('toTime', sql.NVarChar, params.toTime)
        .input('lineCode', sql.Int, params.lineCode)
        .input('isShowArchive', sql.Int, params.isShowArchive)
        .execute('Node_Api_Panel_Setting_Tariff_View_V2', async function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }


            var requests = recordsets.recordset.map(async (item) => {
                var tariffRules = await getTariffRules(item.tariffCode)
                var newItem = { ...item, rules: tariffRules }
                return newItem
            })
            Promise.all(requests).then((res) => {
                callback(res);
            })

        });
}

async function getTariffRules(tariffCode) {
    try {
        var res = await new sql.Request()
            .input("tariffCode", sql.Int, tariffCode)
            .execute("Node_Api_Panel_Setting_Tariff_Rules");

        return res.recordset
    } catch (e) {
        return e;
    }
}
function getSettingTariffConditionsV2(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Setting_Tariff_Conditions', function (err, recordsets) {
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
function getSettingTariffParamsV2(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Setting_Tariff_Params', function (err, recordsets) {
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

function addSettingTariffV2(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params?._userCode)
        .input('tariffName', sql.NVarChar, params?.tariffName)
        .input('companyCode', sql.Int, params?.companyCode)
        .input('lineCode', sql.Int, params?.lineCode)
        .input('classCode', sql.Int, params?.classCode)
        .input('degree', sql.Int, params?.degree)
        .input('fromSt', sql.Int, params?.fromSt)
        .input('toSt', sql.Int, params?.toSt)
        .input('pricePerKM', sql.Int, params?.pricePerKM)
        .input('incomePrice', sql.Int, params?.incomePrice)
        .input('pricePerStoppingMin', sql.Int, params?.pricePerStoppingMin)
        .input('pricePerTrafficMin', sql.Int, params?.pricePerTrafficMin)
        .input('pricePerMovingMin', sql.Int, params?.pricePerMovingMin)
        .input('maxStopSpeed', sql.Int, params?.maxStopSpeed)

        .input('specialPercent', sql.Int, params?.specialPercent)
        .input('useInTaximeter', sql.Int, params?.useInTaximeter)
        .input('useInCustomer', sql.Int, params?.useInCustomer)
        .input('useInOperator', sql.Int, params?.useInOperator)
        .input('roundNumber', sql.Int, params?.roundNumber)
        .input('startTime', sql.NVarChar, params?.startTime)
        .input('endTime', sql.NVarChar, params?.endTime)
        .input('rules', sql.NVarChar, JSON.stringify(params?.rules))
        .execute('Node_Api_Panel_Setting_Tariff_Add_V2', function (err, recordsets) {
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
function updateSettingTariffV2(params, callback, error) {

    new sql.Request()
        .input('userCode', sql.Int, params?._userCode)
        .input('tariffCode', sql.Int, params?.tariffCode)
        .input('tariffName', sql.NVarChar, params?.tariffName)
        .input('companyCode', sql.Int, params?.companyCode)
        .input('lineCode', sql.Int, params?.lineCode)
        .input('classCode', sql.Int, params?.classCode)
        .input('degree', sql.Int, params?.degree)
        .input('fromSt', sql.Int, params?.fromSt)
        .input('toSt', sql.Int, params?.toSt)
        .input('pricePerKM', sql.Int, params?.pricePerKM)
        .input('incomePrice', sql.Int, params?.incomePrice)
        .input('pricePerStoppingMin', sql.Int, params?.pricePerStoppingMin)
        .input('pricePerTrafficMin', sql.Int, params?.pricePerTrafficMin)
        .input('pricePerMovingMin', sql.Int, params?.pricePerMovingMin)
        .input('maxStopSpeed', sql.Int, params?.maxStopSpeed)

        .input('specialPercent', sql.Int, params?.specialPercent)
        .input('useInTaximeter', sql.Int, params?.useInTaximeter)
        .input('useInCustomer', sql.Int, params?.useInCustomer)
        .input('useInOperator', sql.Int, params?.useInOperator)
        .input('roundNumber', sql.Int, params?.roundNumber)
        .input('startTime', sql.NVarChar, params?.startTime)
        .input('endTime', sql.NVarChar, params?.endTime)
        .input('rules', sql.NVarChar, JSON.stringify(params?.rules))
        .execute('Node_Api_Panel_Setting_Tariff_Update_V2', function (err, recordsets) {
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
function archiveSettingTariffV2(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('tariffCode', sql.Int, params?.tariffCode)
        .execute('Node_Api_Panel_Setting_Tariff_Archive_V2', function (err, recordsets) {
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
function archiveSettingTariff(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('tId', sql.Int, params?.tId)
        .execute('Node_Api_Panel_Setting_Tariff_Archive', function (err, recordsets) {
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
function updateSettingTariff(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('tariffName', sql.NVarChar, params?.tariffName)
        .input('minPriceDay', sql.Int, params?.minPriceDay)
        .input('minPriceNight', sql.Int, params?.minPriceNight)
        .input('incomePrice', sql.Int, params?.incomePrice)
        .input('pricePerKM', sql.Int, params?.pricePerKM)
        .input('pricePerStopingMin', sql.Int, params?.pricePerStopingMin)
        .input('pricePerMovingMin', sql.Int, params?.pricePerMovingMin)
        .input('freeDistance', sql.Int, params?.freeDistance)
        .input('freeStopTime', sql.Int, params?.freeStopTime)
        .input('freeMoveTime', sql.Int, params?.freeMoveTime)
        .input('roundNumber', sql.Int, params?.roundNumber)
        .input('maxStopSpeed', sql.Int, params?.maxStopSpeed)
        .input('startStation', sql.Int, params?.startStation)
        .input('endStation', sql.Int, params?.endStation)
        .input('nightFrom', sql.Int, params?.nightFrom)
        .input('nightTo', sql.Int, params?.nightTo)
        .input('coolerPrice', sql.Int, params?.coolerPrice)
        .input('insurancePrice', sql.Int, params?.insurancePrice)
        .input('extraPassenger', sql.Int, params?.extraPassenger)
        .input('extraLoad', sql.Int, params?.extraLoad)
        .input('back2originPercent', sql.Int, params?.back2originPercent)
        .input('percentSecondPathFromStartPrice', sql.Int, params?.percentSecondPathFromStartPrice)
        .input('classCode', sql.Int, params?.classCode)
        .input('archiveDate', sql.NVarChar, params?.archiveDate)
        .input('saveDate', sql.NVarChar, params?.saveDate)
        .input('staticPrice', sql.Int, params?.staticPrice)
        .input('parkingPrice', sql.Int, params?.parkingPrice)
        .input('nightPercent', sql.Int, params?.nightPercent)
        .input('dayPercent', sql.Int, params?.dayPercent)
        .input('specialPercent', sql.Int, params?.specialPercent)
        .input('companyCode', sql.Int, params?.companyCode)
        .input('lineCode', sql.Int, params?.lineCode)
        .input('carDegree', sql.Int, params?.carDegree)
        .input('toArea', sql.Int, params?.toArea)
        .input('useInTaximeter', sql.Int, params?.useInTaximeter)
        .input('useInCallSevice', sql.Int, params?.useInCallSevice)
        .input('useInAppSevice', sql.Int, params?.useInAppSevice)
        .input('tId', sql.Int, params?.tId)
        .execute('Node_Api_Panel_Setting_Tariff_Update', function (err, recordsets) {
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

function addSettingTariff(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('tariffName', sql.NVarChar, params?.tariffName)
        .input('minPriceDay', sql.Int, params?.minPriceDay)
        .input('minPriceNight', sql.Int, params?.minPriceNight)
        .input('incomePrice', sql.Int, params?.incomePrice)
        .input('pricePerKM', sql.Int, params?.pricePerKM)
        .input('pricePerStopingMin', sql.Int, params?.pricePerStopingMin)
        .input('pricePerMovingMin', sql.Int, params?.pricePerMovingMin)
        .input('freeDistance', sql.Int, params?.freeDistance)
        .input('freeStopTime', sql.Int, params?.freeStopTime)
        .input('freeMoveTime', sql.Int, params?.freeMoveTime)
        .input('roundNumber', sql.Int, params?.roundNumber)
        .input('maxStopSpeed', sql.Int, params?.maxStopSpeed)
        .input('startStation', sql.Int, params?.startStation)
        .input('endStation', sql.Int, params?.endStation)
        .input('nightFrom', sql.Int, params?.nightFrom)
        .input('nightTo', sql.Int, params?.nightTo)
        .input('coolerPrice', sql.Int, params?.coolerPrice)
        .input('insurancePrice', sql.Int, params?.insurancePrice)
        .input('extraPassenger', sql.Int, params?.extraPassenger)
        .input('extraLoad', sql.Int, params?.extraLoad)
        .input('back2originPercent', sql.Int, params?.back2originPercent)
        .input('percentSecondPathFromStartPrice', sql.Int, params?.percentSecondPathFromStartPrice)
        .input('classCode', sql.Int, params?.classCode)
        .input('archiveDate', sql.NVarChar, params?.archiveDate)
        .input('saveDate', sql.NVarChar, params?.saveDate)
        .input('staticPrice', sql.Int, params?.staticPrice)
        .input('parkingPrice', sql.Int, params?.parkingPrice)
        .input('nightPercent', sql.Int, params?.nightPercent)
        .input('dayPercent', sql.Int, params?.dayPercent)
        .input('specialPercent', sql.Int, params?.specialPercent)
        .input('companyCode', sql.Int, params?.companyCode)
        .input('lineCode', sql.Int, params?.lineCode)
        .input('carDegree', sql.Int, params?.carDegree)
        .input('useInTaximeter', sql.Int, params?.useInTaximeter)
        .input('useInCallSevice', sql.Int, params?.useInCallSevice)
        .input('useInAppSevice', sql.Int, params?.useInAppSevice)
        .input('toArea', sql.Int, params?.toArea)
        .execute('Node_Api_Panel_Setting_Tariff_Add', function (err, recordsets) {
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
function getSettingDriver(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Setting_Driver', function (err, recordsets) {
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
function updateSettingDriver(params, callback, error) {

    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('driverAppVersion', sql.Int, params?.driverAppVersion)
        .input('lastActiveDriverAppVersion', sql.Int, params?.lastActiveDriverAppVersion)
        .input('driverAppUrl', sql.NVarChar(500), params?.driverAppUrl)
        .input('cardBankName', sql.NVarChar(500), params?.cardBankName)
        .input('cardBankNumber', sql.NVarChar(500), params?.cardBankNumber)
        .input('cardOwnerName', sql.NVarChar(500), params?.cardOwnerName)
        .input('accountBankName', sql.NVarChar(500), params?.accountBankName)
        .input('accountBankNumber', sql.NVarChar(500), params?.accountBankNumber)
        .input('accountOwnerName', sql.NVarChar(500), params?.accountOwnerName)
        .input('shareTripEnable', sql.Int, params?.shareTripEnable)
        .input('closeTripEnable', sql.Int, params?.closeTripEnable)
        .input('workInStation', sql.Int, params?.workInStation)
        .input('manualStRegister', sql.Int, params?.manualStRegister)
        .input('inPersonEnable', sql.Int, params?.inPersonEnable)
        .input('viewLast10StService', sql.Int, params?.viewLast10StService)
        .input('viewDistInLast10Trip', sql.Int, params?.viewDistInLast10Trip)
        .input('periodNewTripAlarm', sql.Int, params?.periodNewTripAlarm)
        .input('tripCancelable', sql.Int, params?.tripCancelable)
        .input('balanceInMainPage', sql.Int, params?.balanceInMainPage)
        .input('showTripCount', sql.Int, params?.showTripCount)
        .input('reviewPriceEnable', sql.Int, params?.reviewPriceEnable)
        .input('reviewPriceLessAllow', sql.Int, params?.reviewPriceLessAllow)
        .input('maxPriceNotFilled', sql.Int, params?.maxPriceNotFilled)
        .input('limitServiceCharge', sql.Int, params?.limitServiceCharge)
        .input('limitServiceChargePrice', sql.Int, params?.limitServiceChargePrice)
        .input('timeForExitStation', sql.Int, params?.timeForExitStation)
        .input('timeBackToPriority', sql.Int, params?.timeBackToPriority)
        .input('timeStopSendService', sql.Int, params?.timeStopSendService)
        .input('freeSerDistance', sql.Int, params?.freeSerDistance)
        .input('supportNumber', sql.VarChar(11), params?.supportNumber)
        .input('minimumCharge', sql.Int, params?.minimumCharge)
        .input('maximumCharge', sql.Int, params?.maximumCharge)
        .input('onlinePay', sql.Int, params?.onlinePay)
        .input('debtBalanceEnableOnPayment', sql.Int, params?.debtBalanceEnableOnPayment)
        .input('paymentPrice1', sql.Int, params?.paymentPrice1)
        .input('paymentPrice2', sql.Int, params?.paymentPrice2)
        .input('paymentPrice3', sql.Int, params?.paymentPrice3)
        .input('changeRingtoneEnable', sql.Int, params?.changeRingtoneEnable)
        .input('driverTripInPersonEnable', sql.Int, params?.driverTripInPersonEnable)
        .input('driverCarRequestSOS', sql.Int, params?.driverCarRequestSOS)
        .input('driverCanAddIBAN', sql.Int, params?.driverCanAddIBAN)
        .input('driverCanCard2card', sql.Int, params?.driverCanCard2card)
        .input('driverCanAddReceipt', sql.Int, params?.driverCanAddReceipt)
        .input('osmTileSource', sql.NVarChar(500), params?.osmTileSource)
        .input('mapTypeForce', sql.Int, params?.mapTypeForce)
        .input('mapType', sql.NVarChar(20), params?.mapType)
        .input('allowFinishTripAfterMin', sql.Int, params?.allowFinishTripAfterMin)
        .input('driverTripAcceptLongClick', sql.Int, params?.driverTripAcceptLongClick)
        .input('showPassengerCountForDriver', sql.Int, params?.showPassengerCountForDriver)
        .input('showDriverCommissionTurnOver', sql.Int, params?.showDriverCommissionTurnOver)
        .input('dontShowDriverTripPrice', sql.Int, params?.dontShowDriverTripPrice)
        .input('onlyRegisterStInAround', sql.Int, params?.onlyRegisterStInAround)
        .input('currentTripShowEnable', sql.Int, params?.currentTripShowEnable)
        .input('showDriverTurnsEnable', sql.Int, params?.showDriverTurnsEnable)
        .execute('Node_Api_Panel_Setting_Driver_update', function (err, recordsets) {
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
function getSettingOperator(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Setting_Operator', function (err, recordsets) {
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
function updateSettingOperator(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('opAppLastVersion', sql.Int, params?.opAppLastVersion)
        .input('opAppLastActiveVersion', sql.Int, params?.opAppLastActiveVersion)
        .input('opAppDownloadLink', sql.NVarChar(500), params?.opAppDownloadLink)
        .input('canEditOriginStWithCode', sql.Int, params?.canEditOriginStWithCode)
        .execute('Node_Api_Panel_Setting_Operator_update', function (err, recordsets) {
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

function getSettingTripManage(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Setting_Trip_Manage', function (err, recordsets) {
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
function updateSettingTripManage(params, callback, error) {

    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('redStatusPercent', sql.Int, params?.redStatusPercent)
        .input('orangeStatusPercent', sql.Int, params?.orangeStatusPercent)
        .input('notAcceptPercentPunish', sql.Int, params?.notAcceptPercentPunish)
        .input('notAcceptPastDays', sql.Int, params?.notAcceptPastDays)
        .input('autoFreeTripEnable', sql.Int, params?.autoFreeTripEnable)
        .input('autoExit', sql.Int, params?.autoExit)
        .input('driverCanAutoAcceptEnable', sql.Int, params?.driverCanAutoAcceptEnable)
        .input('forceDriverAutoAccept', sql.Int, params?.forceDriverAutoAccept)
        .input('startForceAutoAccept', sql.Int, params?.startForceAutoAccept)
        .input('endForceAutoAccept', sql.Int, params?.endForceAutoAccept)
        .execute('Node_Api_Panel_Setting_Trip_Manage_Update', function (err, recordsets) {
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
function updateSettingAutoFreeTrip(params, callback, error) {

    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('autoFreeTripEnable', sql.Int, params?.autoFreeTripEnable)
        .execute('Node_Api_Panel_Setting_AutoFreeTrip_Update', function (err, recordsets) {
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


function getPayment2Driver(params, callback, error) {

    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('creditDebitType', sql.Int, 1)
        .input('addedBy', sql.Int, params.addedBy)
        .input('driverCode', sql.Int, params.driverCode)
        .input('carCode', sql.Int, params.carCode)
        .input('startDate', sql.NVarChar(100), params.startDate)
        .input('endDate', sql.NVarChar(100), params.endDate)
        .input('desc', sql.NVarChar(100), params.desc)
        .input('toAmount', sql.Numeric(18, 0), params.toAmount)
        .input('fromAmount', sql.Numeric(18, 0), params.fromAmount)
        .input('docNo', sql.NVarChar(100), params.docNo)
        .input('offset', sql.Int, params.offset)
        .execute('Node_Api_Panel_Financial_Driver_View', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            if (recordsets.recordset.length > 0)
                callback({
                    list: recordsets.recordset,
                    listCount: recordsets?.recordset[0]?.totalCount,
                    sumAmount: recordsets?.recordset[0]?.sumAmount
                });
            else {
                callback({
                    list: recordsets.recordset,
                    listCount: 0,
                    sumAmount: 0
                });
            }
        });
}
function getDriverPayment(params, callback, error) {

    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('creditDebitType', sql.Int, 2)
        .input('addedBy', sql.Int, params.addedBy)
        .input('driverCode', sql.Int, params.driverCode)
        .input('carCode', sql.Int, params.carCode)
        .input('startDate', sql.NVarChar(100), params.startDate)
        .input('endDate', sql.NVarChar(100), params.endDate)
        .input('desc', sql.NVarChar(100), params.desc)
        .input('toAmount', sql.Numeric(18, 0), params.toAmount)
        .input('fromAmount', sql.Numeric(18, 0), params.fromAmount)
        .input('docNo', sql.NVarChar(100), params.docNo)
        .input('offset', sql.Int, params.offset)
        .execute('Node_Api_Panel_Financial_Driver_View', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            callback({
                list: recordsets.recordset,
                listCount: recordsets?.recordset[0]?.totalCount,
                sumAmount: recordsets?.recordset[0]?.sumAmount
            });
        });
}
function addPayment2Driver(params, callback, error) {
    if (params?.mId) {
        new sql.Request()
            .input('userCode', sql.Int, params._userCode)
            .input('docNo', sql.NVarChar(50), params.docNo)
            .input('driverCode', sql.Int, params.driverCode)
            .input('carCode', sql.Int, params.carCode)
            .input('amount', sql.Numeric(18, 0), params.amount)
            .input('transactionDate', sql.NVarChar(100), params.transactionDate)
            .input('desc', sql.NVarChar(100), params.desc)
            .input('plaqueStr', sql.NVarChar(15), params.plaqueStr)
            .input('mId', sql.Int, params.mId)
            .execute('Node_Api_Panel_Financial_Driver_Edit', function (err, recordsets) {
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
    } else {
        new sql.Request()
            .input('userCode', sql.Int, params._userCode)
            .input('creditDebitType', sql.Int, 1)
            .input('docNo', sql.NVarChar(50), params.docNo)
            .input('driverCode', sql.Int, params.driverCode)
            .input('carCode', sql.Int, params.carCode)
            .input('amount', sql.Numeric(18, 0), params.amount)
            .input('transactionDate', sql.NVarChar(100), params.transactionDate)
            .input('desc', sql.NVarChar(100), params.desc)
            .input('plaqueStr', sql.NVarChar(15), params.plaqueStr)
            .execute('Node_Api_Panel_Financial_Driver_Add', function (err, recordsets) {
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
}
function addDriverPayment(params, callback, error) {

    if (params?.mId) {
        new sql.Request()
            .input('userCode', sql.Int, params._userCode)
            .input('docNo', sql.NVarChar(50), params.docNo)
            .input('driverCode', sql.Int, params.driverCode)
            .input('carCode', sql.Int, params.carCode)
            .input('amount', sql.Numeric(18, 0), params.amount)
            .input('transactionDate', sql.NVarChar(100), params.transactionDate)
            .input('desc', sql.NVarChar(100), params.desc)
            .input('plaqueStr', sql.NVarChar(15), params.plaqueStr)
            .input('mId', sql.Int, params.mId)
            .execute('Node_Api_Panel_Financial_Driver_Edit', function (err, recordsets) {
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
    } else {
        new sql.Request()
            .input('userCode', sql.Int, params._userCode)
            .input('creditDebitType', sql.Int, 2)
            .input('docNo', sql.NVarChar(50), params.docNo)
            .input('driverCode', sql.Int, params.driverCode)
            .input('carCode', sql.Int, params.carCode)
            .input('amount', sql.Numeric(18, 0), params.amount)
            .input('transactionDate', sql.NVarChar(100), params.transactionDate)
            .input('desc', sql.NVarChar(100), params.desc)
            .input('plaqueStr', sql.NVarChar(15), params.plaqueStr)
            .execute('Node_Api_Panel_Financial_Driver_Add', function (err, recordsets) {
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

}
function getDriverBalance(params, callback, error) {

    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('driverCode', sql.Int, params.driverCode)
        .execute('Node_Api_Panel_Driver_Balance', function (err, recordsets) {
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
function deleteFinancialDoc(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('mId', sql.Int, params.mId)
        .execute('Node_Api_Panel_Financial_Driver_Delete', function (err, recordsets) {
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

function getNews(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('offset', sql.Int, params.offset)
        .execute('Node_Api_Panel_News_View', function (err, recordsets) {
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

function addNews(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('title', sql.NVarChar, params.title)
        .input('content', sql.NVarChar, params.content)
        .input('picUrl', sql.NVarChar, params.picUrl)
        .input('webLinkUrl', sql.NVarChar, params.webLinkUrl)
        .input('startDate', sql.DateTime2(7), params.startDate)
        .input('endDate', sql.DateTime2(7), params.endDate)
        .input('forDrivers', sql.TinyInt, params.forDrivers)
        .input('forOperators', sql.TinyInt, params.forOperators)
        .input('forCustomers', sql.TinyInt, params.forCustomers)
        .input('priority', sql.TinyInt, params.priority)
        .input('endCode', sql.Int, params.endCode)
        .input('startCode', sql.Int, params.startCode)
        .execute('Node_Api_Panel_News_Add', function (err, recordsets) {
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

function updateNews(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('id', sql.Int, params.id)
        .input('title', sql.NVarChar(70), params.title)
        .input('content', sql.NVarChar(300), params.content)
        .input('picUrl', sql.NVarChar(500), params.picUrl)
        .input('webLinkUrl', sql.NVarChar(500), params.webLinkUrl)
        .input('startDate', sql.DateTime2(7), params.startDate)
        .input('endDate', sql.DateTime2(7), params.endDate)
        .input('forDrivers', sql.TinyInt, params.forDrivers)
        .input('forOperators', sql.TinyInt, params.forOperators)
        .input('forCustomers', sql.TinyInt, params.forCustomers)
        .input('priority', sql.TinyInt, params.priority)
        .input('endCode', sql.Int, params.endCode)
        .input('startCode', sql.Int, params.startCode)
        .execute('Node_Api_Panel_News_Edit', function (err, recordsets) {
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

function deleteNews(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('id', sql.Int, params.id)
        .execute('Node_Api_Panel_News_Delete', function (err, recordsets) {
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
function searchOffline(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('oStCode', sql.Int, params?.oStCode)
        .input('searchTerm', sql.NVarChar, params?.term)
        .execute('Node_Api_Panel_IO_Point_SearchOffline', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback({ count: recordsets?.recordset?.length, items: recordsets?.recordset });
        });
}
function uncancelTrip(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('tripCode', sql.Int, params?.tripCode)
        .execute('Node_Api_Panel_Trip_Uncancel', function (err, recordsets) {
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

async function calcPriceWithDistance(params, callback, error) {

    const table = new sql.Table();
    table.columns.add("rowId", sql.Int);
    table.columns.add("address", sql.NVarChar(500));
    table.columns.add("lat", sql.Numeric(18, 6));
    table.columns.add("lng", sql.Numeric(18, 6));
    table.columns.add("distance", sql.Int);
    table.columns.add("duration", sql.Int);
    table.columns.add("traffic", sql.Int);
    table.columns.add("isBack2Origin", sql.Int);

    if (params?.calcPriceByRouting == 0) {
        params.addresses.forEach((element, i) => {
            table.rows.add(
                i + 1,
                element.address,
                element.lat,
                element.lng,
                params?.distance,
                params?.duration,
                params?.traffic,
                0
            );
        });


        var p = {
            ...params,
            addresses: table,
        };


        var result = {
            ...await calcPriceAsync(p),
            route: {
                distance: params?.distance,
                distanceStr: (Math.round(params?.distance / 1000 * 100) / 100).toFixed(2) + " کیلومتر",
                duration: params?.duration,
                durationStr: (Math.round(params?.duration / 60 * 100) / 100).toFixed(2) + " دقیقه",
                traffic: params?.traffic,
                trafficStr: (Math.round(params?.traffic / 60 * 100) / 100).toFixed(2) + " دقیقه",


            }
        }
        callback(result);
    } else {
        geography.direction(params.addresses, async route => {
            params.addresses.forEach((element, i) => {
                table.rows.add(
                    i + 1,
                    element.address,
                    element.lat,
                    element.lng,
                    route?.legs[i - 1]?.distance,
                    route?.legs[i - 1]?.duration,
                    route?.legs[i - 1]?.traffic,
                    0
                );
            });

            var p = {
                ...params,
                addresses: table,
            };

            var result = { ...await calcPriceAsync(p), route }
            callback(result);
        }, err => {
            error(err)
        });
    }

}
async function calcPriceAsync(params) {
    try {
        var res = await new sql.Request()
            .input("companyCode", sql.Int, params?._companyCode)
            .input("lineCode", sql.Int, params.lineCode)
            .input("oStCode", sql.Int, params.oStCode)
            .input("morePeople", sql.Bit, params.morePeople ?? 0)
            .input("moreLoad", sql.Bit, params.extraLoad ?? 0)
            .input("disposal", sql.Bit, params.disposal ?? 0)
            .input("cooler", sql.Bit, params.cooler ?? 0)
            .input("driverSex", sql.TinyInt, params.driverSex ?? 0)
            .input("stopTime", sql.Int, params.stopTime)
            .input("addresses", params.addresses)
            .input("backToOrigin", sql.Bit, params.backToOrigin)
            .input("classCode", sql.Int, params.classCode)
            .input("discountCode", sql.NVarChar(100), params.discountCode)
            .input("extraFare", sql.Decimal(18, 0), params.additionalFare)
            .input("phoneNumber", sql.NVarChar(11), params?.phoneNumber)
            .input("custName", sql.NVarChar, params?.custName)
            .input("userCode", sql.Int, params._userCode)
            .input("reserveTime", sql.NVarChar(100), params?.reserveTime)
            .input("escortCount", sql.Int, params?.escortCount)
            .input("parking", sql.Int, params?.parking)
            .input("driverCode", sql.Int, params?.driverCode)
            .input("smartCode", sql.Int, params?.smartCode)
            .input("carCode", sql.Int, params?.carCode)
            .input("p2", sql.Int, params?.p2)
            .input("p3", sql.Int, params?.p3)
            .input("ph", sql.NChar, params?.ph)
            .input("pIran", sql.Int, params?.pIran)
            .execute("Node_Api_Panel_Calc_Price");

        return res.recordset[0]
    } catch (e) {
        return e;
    }
}

function pointIOTurnView(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('lineCode', sql.Int, params._lineCode)
        .input('stCode', sql.Int, params?.stCode)
        .input('classCode', sql.Int, params?.classCode)
        .input('pageNumber', sql.Int, params.pageNumber)
        .input('driverCode', sql.Int, params.driverCode)
        .input('driverName', sql.NVarChar, params.driverName)
        .input('carType', sql.NVarChar, params.carType)
        .execute('Node_Api_Panel_IO_Point_Turns_View', function (err, recordsets) {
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

function pointIODriver2St(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('lineCode', sql.Int, params._lineCode)
        .input('stCode', sql.Int, params.stCode)
        .input('driverCode', sql.Int, params.driverCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .execute('Node_Api_Panel_IO_Point_Driver2St', function (err, recordsets) {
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


function pointIOTripCancel(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('lineCode', sql.Int, params._lineCode)
        .input('tripCode', sql.Int, params.tripCode)
        .input('autoSendNextTurn', sql.Bit, params.autoSendNextTurn)
        .execute('Node_Api_Panel_IO_Point_Trip_Cancel', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            var result = recordsets.recordsets[recordsets.recordsets.length - 1][0]
            var tripCode = result.tripCode
            if (tripCode > 0)
                driverDB.driverAcceptNotify(result.tripCode)
            callback(result);
        });
}

function pointIOPrint(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('tripCode', sql.Int, params.tripCode)
        .execute('Node_Api_Panel_IO_Point_Print', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            const result = recordsets?.recordset[0];

            // همه فیلدهای متنی رو بررسی و اصلاح کن
            for (let key in result) {
                if (typeof result[key] === 'string') {
                    result[key] = result[key].replace(/\\n/g, '\n');
                }
            }

            callback(result);
            // callback(recordsets?.recordset[0]);
        });
}


function pointIOUpdateRFID(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('stCode', sql.Int, params.stCode)
        .execute('Node_Api_Panel_Io_Point_RFID_Update', function (err, recordsets) {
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
function addPhysicalAction(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('title', sql.NVarChar(100), params.title)
        .input('desc', sql.NVarChar(500), params.desc)
        .input('actionUrl', sql.NVarChar(500), params.actionUrl)
        .input('stCode', sql.Int, params.stCode)
        .input('companyCode', sql.Int, params._companyCode)
        .execute('Node_Api_Panel_Physical_Action_Add', function (err, recordsets) {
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

function deletePhysicalAction(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('actionCode', sql.Int, params.actionCode)
        .execute('Node_Api_Panel_Physical_Action_Delete', function (err, recordsets) {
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
function getPhysicalAction(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('stCode', sql.Int, params.actionCode)
        .execute('Node_Api_Panel_Physical_Action_View', function (err, recordsets) {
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

function pointIOBasicInfo(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('lineCode', sql.Int, params._lineCode)
        .execute('Node_Api_Panel_IO_Point_Basic_Info', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            var result = {
                classList: recordsets?.recordsets[1],
                stations: recordsets?.recordsets[0],
                mapCityArea: recordsets?.recordsets[2]
            }

            callback(result);
        });
}
function pointIOAuthentication(params, callback, error) {
    new sql.Request()
        .input('phoneNumber', sql.NVarChar, params.phoneNumber)
        .execute('Node_Api_Panel_IO_Point_Authentication', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            var result = recordsets.recordset[0]
            sendSmsVerify(result?.verifyCode, result?.phoneNumber)
            callback({ twoStepVerify: true, ttl: result.allowReqAfterSec, phoneNumberHashed: result.phoneNumberHashed })

        });
}

function pointIOVerify(params, callback, error) {
    new sql.Request()
        .input('phoneNumber', sql.NVarChar, params.phoneNumber)
        .input('verifyCode', sql.NVarChar, params.verifyCode)
        .execute('Node_Api_Panel_IO_Point_Verify_Code', function (err, recordsets) {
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

async function pointIOTripInsert(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('tempTripCode', sql.Int, params?.tempTripCode)
        .input('plaque', sql.NVarChar, params?.plaque)
        .input('routePathStr', sql.NVarChar, params?.routePathStr)
        .input('isWithOutDest', sql.SmallInt, params?.isWithOutDest)
        .input('carCode', sql.Int, params?.carCode)
        .input('driverCode', sql.Int, params?.driverCode)
        .input('smartCode', sql.Int, params?.smartCode)
        .input('oStCode', sql.Int, params?.oStCode)
        .input('classCode', sql.Int, params?.classCode)
        .input('customerName', sql.NVarChar, params?.customerName)
        .input('customerPhone', sql.NVarChar, params?.customerPhone)
        .execute('Node_Api_Panel_IO_Point_Trip_Insert', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            if (recordsets.returnValue == 1) {
                driverDB.driverAcceptNotify(recordsets?.recordset[0].tripCode)
                sendMessage(recordsets?.recordset[0]?.smsText, recordsets?.recordset[0].smsReciver)
                callback({ status: true, ...recordsets?.recordset[0] });

            }
            else {
                callback({ status: false, statusCode: recordsets?.returnValue, ...recordsets?.recordset[0] });
            }
        });
}

function tripDetails(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('tripCode', sql.Int, params?.tripCode)
        .execute('Node_Api_Panel_Trip_Details', async function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            var result = {
                ...recordsets?.recordset[0],
                addresses: await getTripAddresses(params?.tripCode)
            }
            callback(result);
        });
}
async function getTripAddresses(tripCode) {
    try {
        var result = await new sql.Request()
            .input('tripCode', sql.Int, tripCode)
            .execute("Node_Api_Panel_Trip_Addresses_Get");
        return result?.recordset
    } catch (e) {
        return [];
    }
}

function getTripPriceDetails(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('tripCode', sql.Int, params?.tripCode)
        .execute('Node_Api_Panel_Trip_Price_Details', async function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            var priceInfo = recordsets?.recordsets[0][0]
            priceInfo = { ...priceInfo, priceDetails: recordsets?.recordsets[1] }

            callback(priceInfo);
        });
}

async function tripSearch(offset, pageSize, persianTitle, params) {
    try {
        const query = loadQuery('report_trips.sql');
        const res = await connections(params?.period)
            .input('userCode', sql.Int, params?._userCode)
            .input('companyCode', sql.Int, params?._companyCode)
            .input('mobile', sql.NVarChar, params?.mobile)
            .input('custName', sql.NVarChar, normalizePersianChar(params?.custName))
            .input('custCode', sql.Int, params?.custCode)
            .input('driverCode', sql.Int, params?.driverCode)
            .input('smartCode', sql.Int, params?.smartCode)
            .input('oStCode', sql.Int, params?.oStCode)
            .input('tripCode', sql.Int, params?.tripCode)
            .input('offset', sql.Int, offset)
            .input('pageSize', sql.Int, pageSize)
            .input('p2', sql.NChar(2), params?.p2)
            .input('p3', sql.NChar(3), params?.p3)
            .input('ph', sql.NChar(1), params?.ph)
            .input('fromDate', sql.NVarChar, params?.fromTime)
            .input('toDate', sql.NVarChar, params?.toTime)
            .query(query)

        var result = res?.recordset
        if (persianTitle) {

            const ee = result.map((item) => ({
                "کد سفر": item.tripCode,
                "وضعیت سفر": item.statusStr,
                "تاریخ تماس": yyyymmdd(item.callDate),
                "ساعت تماس": item?.callTime,
                "ساعت رسیدن": hhmmss(item.arrivedTime),
                "ساعت سوار شدن": item?.pugTime,
                "ساعت اعزام": item?.sendTime,
                "ساعت اتمام": item?.endTime,
                "نحوه درخواست": item.agentTypeStr,
                "نحوه دریافت": item.acceptTypeStr,
                "تعداد سفر مشتری": item.tripCount,
                "نوع خودرو": item.carType,
                "رنگ خودرو": item.carColor,
                "کد راننده": item.driverCode,
                "همراه راننده": item.drvMobile,
                "نام راننده": item.drvName + ' ' + item.drvFamily,
                "کد مشتری": item.custCode,
                "همراه مشتری": item.custMobile,
                "توضیحات ثابت سفر": item.defDesc,
                "توضیحات سفر": item.dynamicDesc,
                "توضیحات سیستم": item.sysDesc,
                "نوع سفر": item.tripType,
                "آدرس مبدا": item.originAddr,
                "ایستگاه مبدا": item.originSt,
                "آدرس مقصد": item.d1Address,
                "ایستگاه مقصد": item.d1StCode,
                "آدرس مقصد2": item.d2Address,
                "ایستگاه مقصد2": item.d2StCode,
                "مبلغ سفر": item.tripPrice,
                "مبلغ ثبتی": item.tripPriceStr,
                "مبلغ ثبتی": item.finalPriceStr,
                "توضیحات قیمت": item.priceDesc,
                "میزان توقف": item.stopTime,
                "مسافت اضافه": item.extraKm,
                "مبلغ اضافه": item.extraFare,
                "حداقل اضافه": item.minFare,
                "بازگشت به مبدا": item.backToOrigin,
                "بار اضافه": item.extraLoad,
                "مسافر اضافه": item.extraPassenger,
                "نحوه پرداخت": item.payType,
                "اپراتور تلفن": item.opTel,
                "اپراتور ناظر": item.opBisim,
                "پلاک": item.plaque,
                "گزینه ها سفر": item.tags,
                "مسافت": item?.calcDistance,
                "مسیر": item?.routePathStr,
                "مدت سفر": item?.duration,
                "نوع درخواست راننده": item?.cancelType,
                "گروه راننده": item?.drvGroup,
                "شیفت سفر": item?.tripShift,
                "کد ملی راننده": item?.natCode,
                "مسافت": item?.distance,
                "مدت سفر": item?.duration,
                "زمان ترافیک": item?.trafficDuration,
                "تعرفه روز": item?.dayTariff,
                "تعرفه شب": item?.nightTariff,
                "درصد شرایط اب و هوایی": item?.weatherPercent
            }));
            return ee;
        } else {
            return result
        }

    } catch (e) {
        console.log(e)
        return [];
    }
}
async function tripSummary(offset, pageSize, persianTitle, params) {
    try {
        const query = loadQuery('report_trips_summary.sql');
        const res = await connections(params?.period)
            .input('userCode', sql.Int, params?._userCode)
            .input('companyCode', sql.Int, params?._companyCode)
            .input('mobile', sql.NVarChar, params?.mobile)
            .input('custName', sql.NVarChar, normalizePersianChar(params?.custName))
            .input('custCode', sql.Int, params?.custCode)
            .input('driverCode', sql.Int, params?.driverCode)
            .input('smartCode', sql.Int, params?.smartCode)
            .input('oStCode', sql.Int, params?.oStCode)
            .input('tripCode', sql.Int, params?.tripCode)
            .input('offset', sql.Int, offset)
            .input('pageSize', sql.Int, pageSize)
            .input('p2', sql.NChar(2), params?.p2)
            .input('p3', sql.NChar(3), params?.p3)
            .input('ph', sql.NChar(1), params?.ph)
            .input('fromDate', sql.NVarChar, params?.fromTime)
            .input('toDate', sql.NVarChar, params?.toTime)
            .query(query)

        var result = res?.recordset
        if (persianTitle) {
            const ee = result.map((item) => ({
                "کد سفر": item.tripCode,
                "وضعیت سفر": item.statusStr,
                "تاریخ تماس": yyyymmdd(item.callDate),
                "ساعت اعزام": item?.sendTime,
                "نام مشترک": item.custName,
                "همراه مشتری": item.custMobile,
                "کد راننده": item.driverCode,
                "نام راننده": item.drvName + ' ' + item.drvFamily,
                "نوع راننده": item.ownerTypeStr,
                "همراه راننده": item.drvMobile,
                "کد ملی راننده": item?.natCode,
                "پلاک": item.plaque,
                "نوع خودرو": item.carType,
                "رنگ خودرو": item.carColor,
                "آدرس مبدا": item.originAddr,
                "آدرس مقصد": item.d1Address,
                "آدرس مقصد2": item.d2Address,
                "کرایه سفر": item.finalPriceStr,
            }));
            return ee;
        } else {
            return result
        }
    } catch (e) {
        console.log(e)
        return [];
    }
}
async function getComplaints(offset, pageSize, persianTitle, params) {
    try {
        const query = loadQuery('report_complaints.sql');

        const res = await connections(params?.period)
            .input('userCode', sql.Int, params?._userCode)
            .input('companyCode', sql.Int, params?._companyCode)
            .input('searchTerm', sql.NVarChar, params?.searchTerm)
            .input('driverCode', sql.Int, params?.driverCode)
            .input('smartCode', sql.Int, params?.smartCode)
            .input('complaintCode', sql.Int, params?.complaintCode)
            .input('offset', sql.Int, offset)
            .input('pageSize', sql.Int, pageSize)
            .input('fromDate', sql.NVarChar, params?.fromTime)
            .input('toDate', sql.NVarChar, params?.toTime)
            .query(query);

        var result = res?.recordset
        if (persianTitle) {
            const ee = result.map((item) => ({
                "تاریخ ثبت": item.saveDate,
                "ساعت ثبت": item.saveTime,
                "تاریخ پیگیری": item.handleDate,
                "کد سفر": item.tripCode,
                "کد راننده": item.driverCode,
                "کد هوشمند": item.smartCode,
                "نام راننده": item.drvName,
                "پلاک": item.plaque,
                "نوع شکایت": item.complaintTypeStr,
                "شرح شکایت": item.complaintDesc,
                "نام مشترک": item.custName,
                "تلفن تماس مشترک": item.custTel,
                "تلفن همراه مشترک": item.custMobile,
                "نتیجه": item.resultStr,
                "وضعیت نتیجه": item.result,
                "آدرس مبدا": item.oAddress,
                "آدرس مقصد": item.dAddress,
                "کاربر پیگیری کننده": item.handlingUserName
            }));
            return ee;
        } else {
            return result
        }

    } catch (e) {
        console.log(e)
        return [];
    }
}

function getReportTripCount(params, callback, error) {
    const query = loadQuery('report_trips_count.sql');
    connections(params?.period)
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('fromDriverCode', sql.Int, params?.fromDriverCode)
        .input('toDriverCode', sql.Int, params?.toDriverCode)
        .input('toStCode', sql.Int, params?.toStCode)
        .input('fromStCode', sql.Int, params?.fromStCode)
        .input('fromDate', sql.NVarChar, params?.fromTime)
        .input('toDate', sql.NVarChar, params?.toTime)
        .query(query, function (err, recordsets) {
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

function getCarLineHistory(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('carCode', sql.Int, params?.carCode)
        .execute('Node_Api_Panel_CarLine_History', function (err, recordsets) {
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

function getCarDriversHistory(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('carCode', sql.Int, params?.carCode)
        .execute('Node_Api_Panel_CarDrivers_History', function (err, recordsets) {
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
function getShiftGroups(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Shift_Group', function (err, recordsets) {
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

function addShiftGroup(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('shiftGroupName', sql.NVarChar, params?.shiftGroupName)
        .input('maxMemberCount', sql.Int, params?.maxMemberCount)
        .execute('Node_Api_Panel_Shift_Group_Add', function (err, recordsets) {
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
function updateShiftGroup(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('shiftGroupName', sql.NVarChar, params?.shiftGroupName)
        .input('maxMemberCount', sql.Int, params?.maxMemberCount)
        .input('shiftGroupCode', sql.Int, params?.shiftGroupCode)

        .execute('Node_Api_Panel_Shift_Group_Update', function (err, recordsets) {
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
function deleteShiftGroup(params, callback, error) {

    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('shiftGroupCode', sql.Int, params?.shiftGroupCode)
        .execute('Node_Api_Panel_Shift_Group_Delete', function (err, recordsets) {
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
function getShiftGroupMembers(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('shiftGroupCode', sql.Int, params.shiftGroupCode)
        .execute('Node_Api_Panel_Shift_Group_Member', function (err, recordsets) {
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
function updateShiftGroupMember(params, callback, error) {

    const members = new sql.Table();
    members.columns.add("smartCode", sql.BigInt);
    members.columns.add("driverCode", sql.BigInt);
    members.columns.add("carCode", sql.BigInt);

    params?.members?.forEach(member => {
        members.rows.add(member.smartCode,
            member.driverCode,
            null);
    });
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('shiftGroupCode', sql.Int, params.shiftGroupCode)
        .input('members', members)
        .execute('Node_Api_Panel_Shift_Group_Member_Update', function (err, recordsets) {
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
function getShiftPattern(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Shift_Pattern', function (err, recordsets) {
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
function addShiftPattern(params, callback, error) {
    let groups = params?.shiftGroupCode?.join(',');
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('shiftCode', sql.Int, params?.shiftCode)
        .input('shiftGroupCode', sql.NVarChar, groups)
        .input('dayNumber', sql.Int, params?.dayNumber)
        .input('forcePresence', sql.Bit, params?.forcePresence)
        .input('forceAbsenceAtOtherTimes', sql.Bit, params?.forceAbsenceAtOtherTimes)
        .input('forceAbsence', sql.Bit, params?.forceAbsence)
        .execute('Node_Api_Panel_Shift_Pattern_Insert', function (err, recordsets) {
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
function deleteShiftPattern(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('patternCode', sql.Int, params?.patternCode)

        .execute('Node_Api_Panel_Shift_Pattern_Delete', function (err, recordsets) {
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
function releaseShiftPattern(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('fromDate', sql.NVarChar, params?.fromDate)
        .input('toDate', sql.NVarChar, params?.toDate)

        .execute('Node_Api_Panel_Shift_Pattern_Release', function (err, recordsets) {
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
function getShiftPreview(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('stCode', sql.Int, params?.stCode)
        .input('lineCode', sql.Int, params?.lineCode)
        .execute('Node_Api_Panel_Shift_Preview', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            callback(recordsets?.recordset ?? []);
        });
}


async function getShiftReport(offset, pageSize, persianTitle, params) {
    try {
        const res = await connections(params?.period)
            .input('userCode', sql.Int, params._userCode)
            .input('shiftCode', sql.Int, params?.shiftCode)
            .input('shiftGroupCodes', sql.NVarChar, JSON.stringify(params?.shiftGroupCode))
            .input('startTime', sql.NVarChar, params?.startTime)
            .input('endTime', sql.NVarChar, params?.startTime)
            .input('status', sql.Int, params?.status)
            .input('driverCode', sql.Int, params?.driverCode)
            .input('offset', sql.Int, offset)
            .input('pageSize', sql.Int, pageSize)
            .execute('Node_Api_Panel_Report_Shift');

        var result = res?.recordset
        if (persianTitle) {
            const ee = result.map((item) => ({
                "کد راننده": item?.driverCode,
                "همراه راننده": item?.drvMobile,
                "نام راننده": item?.drvName,
                "کد ملی راننده": item?.natCode,
                "تعداد حضور": item?.inStCount,
                "تعداد سفر": item?.tripCount,
                "وضعیت": item?.statusStr,
                "وضعیت الزام حضور": item?.forcePresence,
                "وضعیت الزام عدم حضور": item?.forceAbsence,
            }));
            return ee;
        } else {
            return result
        }

    } catch (e) {
        console.log(e)
        return [];
    }
}


function getShifts(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Shifts', function (err, recordsets) {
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
function addShift(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('shiftName', sql.NVarChar, params?.shiftName)
        .input('maxGroupCount', sql.Int, params?.maxGroupCount)
        .input('startTime', sql.NVarChar, params?.startTime)
        .input('endTime', sql.NVarChar, params?.endTime)
        .input('stCode', sql.Int, params?.stCode)
        .input('lineCode', sql.Int, params?.lineCode)
        .execute('Node_Api_Panel_Shift_Add', function (err, recordsets) {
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
function updateShift(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('shiftCode', sql.Int, params.shiftCode)
        .input('shiftName', sql.NVarChar, params?.shiftName)
        .input('maxGroupCount', sql.Int, params?.maxGroupCount)
        .input('startTime', sql.NVarChar, params?.startTime)
        .input('endTime', sql.NVarChar, params?.endTime)
        .input('stCode', sql.Int, params?.stCode)
        .input('lineCode', sql.Int, params?.lineCode)
        .execute('Node_Api_Panel_Shift_Update', function (err, recordsets) {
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
function deleteShift(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('shiftCode', sql.Int, params.shiftCode)
        .execute('Node_Api_Panel_Shift_Delete', function (err, recordsets) {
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

function getTripStatusList(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .execute('Node_Api_Panel_Trip_Status_View', function (err, recordsets) {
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

function deleteDefMsgs(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('id', sql.Int, params?.id)
        .execute('Node_Api_Panel_Def_Msg_Delete', function (err, recordsets) {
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

function getDefMsgs(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('msgType', sql.Int, params?.msgType)
        .execute('Node_Api_Panel_Def_Msg_View', function (err, recordsets) {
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


function addDefMsgs(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('msgType', sql.Int, params?.msgType)
        .input('tripStatus', sql.Int, params?.tripStatus)
        .input('msg', sql.NVarChar(100), params?.msg)
        .execute('Node_Api_Panel_Def_Msg_Insert', function (err, recordsets) {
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

function getCompanies(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .execute('Node_Api_Panel_Companies_View', function (err, recordsets) {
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
function updateCompany(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('coCode', sql.Int, params.coCode)
        .input('coName', sql.NVarChar, params.coName)
        .input('managerName', sql.NVarChar, params.managerName)
        .input('managerFamily', sql.NVarChar, params.managerFamily)
        .input('managerMobile', sql.NVarChar, params.managerMobile)
        .input('address', sql.NVarChar, params.address)
        .input('zipCode', sql.NVarChar, params.zipCode)
        .input('telNo', sql.NVarChar, params.telNo)
        .input('faxNo', sql.NVarChar, params.faxNo)
        .input('email', sql.NVarChar, params.email)
        .input('registerNo', sql.NVarChar, params.registerNo)
        .input('economyNo', sql.NVarChar, params.economyNo)
        .input('nationalCode', sql.NVarChar, params.nationalCode)
        .input('isLegalPerson', sql.Bit, params.isLegalPerson)
        .execute('Node_Api_Panel_Companies_Update', function (err, recordsets) {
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
function addCompany(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('coCode', sql.Int, params.coCode)
        .input('coName', sql.NVarChar, params.coName)
        .input('managerName', sql.NVarChar, params.managerName)
        .input('managerFamily', sql.NVarChar, params.managerFamily)
        .input('managerMobile', sql.NVarChar, params.managerMobile)
        .input('address', sql.NVarChar, params.address)
        .input('zipCode', sql.NVarChar, params.zipCode)
        .input('telNo', sql.NVarChar, params.telNo)
        .input('faxNo', sql.NVarChar, params.faxNo)
        .input('email', sql.NVarChar, params.email)
        .input('registerNo', sql.NVarChar, params.registerNo)
        .input('economyNo', sql.NVarChar, params.economyNo)
        .input('nationalCode', sql.NVarChar, params.nationalCode)
        .input('isLegalPerson', sql.Bit, params.isLegalPerson)
        .execute('Node_Api_Panel_Companies_Add', function (err, recordsets) {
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
function archiveCompany(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('coCode', sql.Int, params.coCode)
        .execute('Node_Api_Panel_Companies_Archive', function (err, recordsets) {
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
function getLast20Trip(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('stCode', sql.Int, params.stCode)
        .input('lineCode', sql.Int, params.lineCode)
        .input('carClass', sql.Int, params.carClass)
        .execute('Node_Api_Panel_IO_Point_GetLast20Trip', function (err, recordsets) {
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
async function getStPolygon(stCode, isNight) {
    try {
        var result = await new sql.Request()
            .input('stCode', sql.Int, stCode)
            .input('isNight', sql.TinyInt, isNight)
            // .input('userCode', sql.Int, userCode)
            // .input('lineCode', sql.Int, lineCode)
            // .input('companyCode', sql.Int, companyCode)
            .execute("Node_Api_Panel_Station_Polygon");
        return result?.recordset
    } catch (e) {
        return [];
    }
}


function getStations(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('lineCode', sql.Int, params?._lineCode)
        .input('stName', sql.NVarChar, params?.stName)
        .input('stCode', sql.Int, params?.stCode)
        .execute('Node_Api_Panel_Stations_View', async function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            var requests = recordsets.recordset.map(async (item) => {
                var polygonStation = await getStPolygon(item.stCode, 0)
                var polygonStationNight = await getStPolygon(item.stCode, 1)
                var newItem = { ...item, polygonStationNight: polygonStationNight, polygonStation: polygonStation }
                return newItem
            })
            Promise.all(requests).then((res) => {
                callback(res);
            })

            // 
        });
}
function updateStations(params, callback, error) {
    const polygonStation = new sql.Table();

    polygonStation.columns.add("rowId", sql.Int);
    polygonStation.columns.add("address", sql.NVarChar(500));
    polygonStation.columns.add("lat", sql.Numeric(18, 6));
    polygonStation.columns.add("lng", sql.Numeric(18, 6));
    polygonStation.columns.add("distance", sql.Int);
    polygonStation.columns.add("duration", sql.Int);

    params?.polygonStation?.forEach(point => {
        polygonStation.rows.add(null, null, point?.lat, point?.lng, null, null);
    });


    const polygonStationNight = new sql.Table();

    polygonStationNight.columns.add("rowId", sql.Int);
    polygonStationNight.columns.add("address", sql.NVarChar(500));
    polygonStationNight.columns.add("lat", sql.Numeric(18, 6));
    polygonStationNight.columns.add("lng", sql.Numeric(18, 6));
    polygonStationNight.columns.add("distance", sql.Int);
    polygonStationNight.columns.add("duration", sql.Int);

    params?.polygonStationNight?.forEach(point => {
        polygonStationNight.rows.add(null, null, point?.lat, point?.lng, null, null);
    });

    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('lineCode', sql.Int, params.lineCode)
        .input('stCode', sql.SmallInt, params.stCode)
        .input('stName', sql.NVarChar, params.stName)
        .input('whiteTo', sql.Int, params.whiteTo)
        .input('yellowTo', sql.Int, params.yellowTo)
        .input('lat', sql.Decimal(18, 6), params.lat)
        .input('lng', sql.Decimal(18, 6), params.lng)
        .input('radius', sql.SmallInt, params.radius)
        .input('capacity', sql.Int, params.capacity)
        .input('stAlt', sql.Int, params.stAlt)
        .input('cancelCall', sql.TinyInt, params.cancelCall)
        .input('autoCancel', sql.TinyInt, params.autoCancel)
        .input('autoExit', sql.TinyInt, params.autoExit)
        .input('autoFreeService', sql.TinyInt, params.autoFreeService)
        .input('outOfCity', sql.TinyInt, params.outOfCity)
        .input('displayForDriver', sql.TinyInt, params.displayForDriver)
        .input('traffical', sql.TinyInt, params.traffical)
        .input('politics', sql.NVarChar, params.politics)
        .input('tripFactorDesc', sql.NVarChar, params.tripFactorDesc)
        .input('polygonStation', polygonStation)
        .input('polygonStationNight', polygonStationNight)
        .execute('Node_Api_Panel_Station_Update', function (err, recordsets) {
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
function deleteStation(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('stCode', sql.SmallInt, params.stCode)
        .execute('Node_Api_Panel_Station_Delete', function (err, recordsets) {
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

function getFrequentAddress(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('stCode', sql.Int, params.stCode)
        .input('lineCode', sql.Int, params.lineCode)
        .execute('Node_Api_Panel_IO_Point_FrequentAddress', function (err, recordsets) {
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
function addFrequentAddress(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('stCode', sql.NVarChar, params.stCode)
        .input('fullAddress', sql.NVarChar, params.fullAddress)
        .input('title', sql.NVarChar, params.title)
        .input('lat', sql.Numeric(18, 6), params.lat)
        .input('lng', sql.Numeric(18, 6), params.lng)
        .input('frequentCode', sql.Int, params.frequentCode)
        .execute('Node_Api_Panel_IO_Point_FrequentAddress_Add', function (err, recordsets) {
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
function deleteFrequentAddress(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('frequentCode', sql.Int, params.frequentCode)
        .execute('Node_Api_Panel_IO_Point_FrequentAddress_Delete', function (err, recordsets) {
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

function removeStTurn(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params?._userCode)
        .input('driverCode', sql.Int, params.driverCode)
        .input('turnNumber', sql.Int, -1)
        .execute('Node_Api_Panel_Station_ChangeTurn', function (err, recordsets) {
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
function pointIORemoveStTurn(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params?._userCode)
        .input('driverCode', sql.Int, params.driverCode)
        .input('turnNumber', sql.Int, -1)
        .execute('Node_Api_Panel_Station_ChangeTurn', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            var result = recordsets?.recordset[0];
            if (result?.drvMobile != '0') {
                sendMessage(result?.smsMsg, result?.drvMobile)
            }
            callback(result);
        });
}
function changeStTurn(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params?._userCode)
        .input('driverCode', sql.Int, params.driverCode)
        .input('turnNumber', sql.Int, params.turnNumber)
        .execute('Node_Api_Panel_Station_ChangeTurn', function (err, recordsets) {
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
function add2St(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params?._userCode)
        .input('companyCode', sql.Int, params?._companyCode)
        .input('driverCode', sql.Int, params.driverCode)
        .input('stCode', sql.Int, params.stCode)
        .execute('Node_Api_Panel_Station_Add2Turn', function (err, recordsets) {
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
function getStationDetails(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params?._userCode)
        .input('companyCode', sql.Int, params?._companyCode)
        .input('stCode', sql.Int, params.stCode)
        .execute('Node_Api_Panel_Station_Details', function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback({
                streets: recordsets.recordsets[0],
                details: recordsets.recordsets[1][0],
                polygon: recordsets.recordsets[2]
            });
        });
}



function getWeatherCondition(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params?._userCode)
        .input('companyCode', sql.Int, params?._companyCode)
        .input('offset', sql.Int, params?.offset)
        .execute('Node_Api_Panel_WeatherConditions_View', function (err, recordsets) {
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

function addWeatherCondition(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params?._userCode)
        .input('companyCode', sql.Int, params?._companyCode)
        .input('fromStCode', sql.Int, params?.fromStCode)
        .input('toStCode', sql.Int, params?.toStCode)
        .input('startTime', sql.NVarChar(100), params?.startTime)
        .input('archiveTime', sql.NVarChar(100), params?.archiveTime)
        .input('grade', sql.Int, params?.grade)
        .input('desc', sql.NVarChar(100), params?.desc)
        .execute('Node_Api_Panel_WeatherConditions_Add', function (err, recordsets) {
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

function archiveWeatherCondition(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params?._userCode)
        .input('wId', sql.Int, params?.wId)
        .execute('Node_Api_Panel_WeatherConditions_Archive', function (err, recordsets) {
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



async function createMSSQLBackup() {
    const PROJECT_ROOT = process.cwd(); // یا __dirname برای فایل جاری
    const PUBLIC_DIR = path.join(PROJECT_ROOT, 'public');
    const BACKUPS_DIR = path.join(PUBLIC_DIR, 'backups');



    const timestamp = moment().format('YYYY-MM-DD_HH-mm-ss');
    const backupFileName = `backup_${timestamp}.bak`;
    const backupPath = path.join(BACKUPS_DIR, backupFileName);



    // ایجاد پوشه‌های مورد نیاز اگر وجود ندارند
    if (!fs.existsSync(PUBLIC_DIR)) {
        fs.mkdirSync(PUBLIC_DIR);
    }
    if (!fs.existsSync(BACKUPS_DIR)) {
        fs.mkdirSync(BACKUPS_DIR);
    }

    try {
        // دستور SQL برای ایجاد بکاپ
        // توجه: مسیر بکاپ باید در سرور ویندوز قابل دسترسی باشد
        const backupQuery = `
        BACKUP DATABASE [ebTaxi]
        TO DISK = N'${backupPath}'
        WITH NOFORMAT, INIT,
        NAME = N'[ebTaxi]-Full Database Backup ${timestamp}',
        SKIP, NOREWIND, NOUNLOAD, STATS = 10
      `;

        sql.query(backupQuery)

        console.log('Backup created successfully:', backupFileName, backupPath);
        return backupFileName;
    } catch (error) {
        console.error('Error creating MSSQL backup:', error);
        throw error;
    }
}

async function getStPolygonV2(stCode) {
    try {
        var result = await new sql.Request()
            .input('stCode', sql.Int, stCode)
            // .input('userCode', sql.Int, userCode)
            // .input('lineCode', sql.Int, lineCode)
            // .input('companyCode', sql.Int, companyCode)
            .execute("Node_Api_Panel_Station_Polygon_V2");
        return result?.recordset
    } catch (e) {
        return [];
    }
}

function getStationsV2(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('lineCode', sql.Int, params?._lineCode)
        .input('stName', sql.NVarChar, params?.stName)
        .input('stCode', sql.Int, params?.stCode)
        .execute('Node_Api_Panel_Stations_View_V2', async function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            var requests = recordsets.recordset.map(async (item) => {
                var polygonStation = await getStPolygonV2(item.stCode)
                var newItem = { ...item, stPolygon: polygonStation, polygonStation: polygonStation }
                return newItem
            })
            Promise.all(requests).then((res) => {
                callback(res);
            })

            // 
        });
}
function updateStationsV2(params, callback, error) {
    const polygonStation = new sql.Table();

    polygonStation.columns.add("rowId", sql.Int);
    polygonStation.columns.add("address", sql.NVarChar(500));
    polygonStation.columns.add("lat", sql.Numeric(18, 6));
    polygonStation.columns.add("lng", sql.Numeric(18, 6));
    polygonStation.columns.add("distance", sql.Int);
    polygonStation.columns.add("duration", sql.Int);

    params?.polygonStation?.forEach(point => {
        polygonStation.rows.add(null, null, point?.lat, point?.lng, null, null);
    });


    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('companyCode', sql.Int, params._companyCode)
        .input('lineCode', sql.Int, params.lineCode)
        .input('stCode', sql.SmallInt, params.stCode)
        .input('stName', sql.NVarChar, params.stName)
        .input('whiteTo', sql.Int, params.whiteTo)
        .input('yellowTo', sql.Int, params.yellowTo)
        .input('lat', sql.Decimal(18, 6), params.lat)
        .input('lng', sql.Decimal(18, 6), params.lng)
        .input('radius', sql.SmallInt, params.radius)
        .input('capacity', sql.Int, params.capacity)
        .input('stAlt', sql.Int, params.stAlt)
        .input('cancelCall', sql.TinyInt, params.cancelCall)
        .input('autoCancel', sql.TinyInt, params.autoCancel)
        .input('autoExit', sql.TinyInt, params.autoExit)
        .input('outOfCity', sql.TinyInt, params.outOfCity)
        .input('displayForDriver', sql.TinyInt, params.displayForDriver)
        .input('traffical', sql.TinyInt, params.traffical)
        .input('politics', sql.NVarChar, params.politics)
        .input('tripFactorDesc', sql.NVarChar, params.tripFactorDesc)
        .input('polygonStation', polygonStation)
        .execute('Node_Api_Panel_Station_Update_V2', function (err, recordsets) {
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
function deleteStationV2(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('stCode', sql.SmallInt, params.stCode)
        .execute('Node_Api_Panel_Station_Delete_V2', function (err, recordsets) {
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
function stationCheckV2(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, params._userCode)
        .input('stCode', sql.Int, params.stCode)
        .execute('Node_Api_Panel_Station_Check_V2', function (err, recordsets) {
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
    login: login,
    verify: verify,
    getDrivers: getDrivers,
    addDriver: addDriver,
    deleteDriver: deleteDriver,
    getCars: getCars,
    getCarBasic: getCarBasic,
    updateCar: updateCar,
    getCarOwnerHistory: getCarOwnerHistory,
    getDriverRoute: getDriverRoute,
    getDriversLocation: getDriversLocation,
    getReportTaximeter: getReportTaximeter,
    getDriverLocks: getDriverLocks,
    lockDriver: lockDriver,
    unlockDriver: unlockDriver,
    getReserveList: getReserveList,
    cancelReserve: cancelReserve,
    acceptReserveTrip: acceptReserveTrip,
    getBasicInfo: getBasicInfo,
    addUser: addUser,
    getGroups: getGroups,
    updateGroup: updateGroup,
    deleteGroup: deleteGroup,
    getGroupMembers: getGroupMembers,
    deleteMemberFromGroup: deleteMemberFromGroup,
    insertMemberToGroup: insertMemberToGroup,
    getMonitInfo: getMonitInfo,
    sendTripFreeAlarm: sendTripFreeAlarm,
    referral2Driver: referral2Driver,
    tripCopy: tripCopy,

    driverCheck: driverCheck,
    getStationTurns: getStationTurns,
    tripAssignDriver: tripAssignDriver,
    getChannel: getChannel,
    tripCancelAccept: tripCancelAccept,
    return2turn: return2turn,
    removeUser: removeUser,
    getLines: getLines,
    updateLine: updateLine,
    deleteLine: deleteLine,
    lineCheck: lineCheck,
    getSubscribers: getSubscribers,
    getCarType: getCarType,
    deleteCarType,
    addCarType,
    getCarClass: getCarClass,
    getComplaintTypes: getComplaintTypes,
    getSettingDriver: getSettingDriver,
    updateSettingDriver: updateSettingDriver,
    getSettingTariff: getSettingTariff,
    getSettingTariffV2,
    addSettingTariffV2,
    archiveSettingTariff: archiveSettingTariff,
    updateSettingTariff: updateSettingTariff,
    addSettingTariff: addSettingTariff,
    getDriverPayment: getDriverPayment,
    getPayment2Driver: getPayment2Driver,
    getDriverBalance: getDriverBalance,
    addPayment2Driver: addPayment2Driver,
    addDriverPayment: addDriverPayment,
    deleteFinancialDoc: deleteFinancialDoc,
    getReportVerifyCode: getReportVerifyCode,
    getNews: getNews,
    addNews: addNews,
    updateNews: updateNews,
    deleteNews: deleteNews,
    pointIOTurnView: pointIOTurnView,
    pointIOBasicInfo: pointIOBasicInfo,
    calcPriceWithDistance: calcPriceWithDistance,
    pointIOTripInsert: pointIOTripInsert,
    tripSearch: tripSearch,
    getCompanies: getCompanies,
    updateCompany: updateCompany,
    archiveCompany: archiveCompany,
    addCompany: addCompany,
    pointIODriver2St: pointIODriver2St,
    getLast20Trip: getLast20Trip,
    getFrequentAddress: getFrequentAddress,
    addFrequentAddress: addFrequentAddress,
    deleteFrequentAddress: deleteFrequentAddress,
    getStations: getStations,
    getCarLineAuto: getCarLineAuto,
    updateStations: updateStations,
    getLineTypes: getLineTypes,
    stationCheck: stationCheck,
    pointIOPrint: pointIOPrint,
    pointIOAuthentication: pointIOAuthentication,
    pointIOVerify: pointIOVerify,
    getReportCountInQue: getReportCountInQue,
    getReportQueIO: getReportQueIO,
    getReportDriverTripCount,
    getReportDriverTripCountNatCode,
    getReportTotalTripMonth: getReportTotalTripMonth,
    getReportTotalTripHour: getReportTotalTripHour,
    directCall,
    tripCancelReject,
    getSurveyOptions,
    addSurveyOptions,
    deleteSurveyOptions,
    getCarLineHistory,
    getCarDriversHistory,
    getDefMsgs,
    deleteDefMsgs,
    addDefMsgs,
    getTripStatusList,
    getCities,
    getReportTimeLine,
    getTurnOverAtTime,
    changeStTurn,
    removeStTurn,
    add2St,
    getStationDetails,
    pointIORemoveStTurn,
    getPhysicalAction,
    addPhysicalAction,
    deletePhysicalAction,
    searchOffline,
    getWeatherCondition,
    addWeatherCondition,
    archiveWeatherCondition,
    getSettingTripManage,
    updateSettingTripManage,
    updateCarType,
    updateSettingAutoFreeTrip,
    pointIOUpdateRFID,
    pointIOTripCancel,
    createMSSQLBackup,
    getSettingOperator,
    updateSettingOperator,
    getReportTripCount,
    tripDetails,
    getReportTripCountHourlyChart,
    getReportTripCountDailyChart,
    getReportTripCountMonthlyChart,
    deleteShift,
    addShift,
    updateShift,
    getShifts,
    getShiftGroups,
    addShiftGroup,
    getShiftGroupMembers,
    updateShiftGroupMember,
    addShiftPattern,
    getShiftPattern,
    releaseShiftPattern,
    deleteShiftPattern,
    updateShiftGroup,
    deleteShiftGroup,
    getShiftPreview,
    getDriverAccessibility,
    getDriverAccessibilityHistory,
    getStPolygonV2,
    updateStationsV2,
    getStationsV2,
    stationCheckV2,
    deleteStation,
    deleteStationV2,
    uncancelTrip,
    getSettingTariffConditionsV2,
    getSettingTariffParamsV2,
    updateSettingTariffV2,
    archiveSettingTariffV2,
    getTripPriceDetails,
    getRFIDs,
    getShiftReport,
    driverSignOut,
    getComplaints,
    getPeriodDB,
    getReportCalls,
    updateSettingTariffV3,
    getSettingTariffV3,
    getQueueList,
    tripSummary
}