var sql = require('mssql');
const basic = require('../../config/basic');
const { config } = require('../../config/path');
const { execProcedures } = require('../../scripts/migrateSQL');
const sms = require('../sms');
const { callIVR, DRV_ARVD, DRV_SEND } = require('../voip');
const h3 = require("h3-js");
const { changeTripTariff, test, getTripRedis, findTariff, findSt, reProcessPrice4Driver, findTripByOldCode } = require('./trip');
const { getTripDriverTariffAndUUID, updateDriverTripTariff2DB } = require('./drivers');
const e = require('express');

function login(params, callback, error) {
    const deviceId =
        params.deviceId
            ? params?.deviceId?.toString()?.substring(0, 17)
            : null;

    new sql.Request()
        .input('nationalCode', sql.NVarChar(15), params.nationalCode)
        .input('deviceId', sql.NVarChar(17), deviceId)
        .execute('Node_Api_Driver_Login_V3', function (err, recordsets) {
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

function verify(params, callback, error) {
    const deviceId =
        params.deviceId
            ? params?.deviceId?.toString()?.substring(0, 17)
            : null;
    new sql.Request()
        .input('nationalCode', sql.NVarChar(15), params?.nationalCode)
        .input('verifyCode', sql.NVarChar(15), params?.verifyCode)
        .input('deviceId', sql.NVarChar(17), deviceId)
        .execute('Node_Api_Driver_Verify', function (err, recordsets) {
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

function checkApp(params, callback, error) {
    new sql.Request()
        .input('appVersion', sql.Int, params.appVersion)
        .input('osType', sql.NVarChar(10), params.osType)
        .input('osVersion', sql.Int, params.osVersion)
        .input('deviceTime', sql.BigInt, params?.deviceTime)
        .execute('Node_Api_Driver_Check_App', function (err, recordsets) {

            // ... error checks
            console.log(err)
            if (err)
                return error(err?.originalError?.info);
            blockedApps(blockedApps => {
                callback({ ...recordsets.recordset[0], blockedApps: blockedApps });
            }, e => {
                return error("خطای در دریافت اطلاعات برنامه های بلاک شده رخ داده است");
            })
        });
}

function blockedApps(callback, error) {
    new sql.Request()
        .execute('Node_Api_Driver_Blocked_Apps', function (err, recordsets) {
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

function getBasicInfo(params, callback, error) {
    const deviceId =
        params.deviceId
            ? params?.deviceId?.toString()?.substring(0, 17)
            : null;
    new sql.Request()
        .input('driverCode', sql.Int, params.driverCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .input('versionCode', sql.Int, params.versionCode)
        .input('deviceId', sql.NVarChar, deviceId)
        .execute('Node_Api_Driver_Basic_Info', function (err, recordsets) {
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

function sync(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.Int, params.driverCode)
        .input('companyCode', sql.Int, params.companyCode)
        .input('carCode', sql.Int, params.carCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('lat', sql.Numeric(9, 6), params.lat)
        .input('lng', sql.Numeric(9, 6), params.lng)

        .input('speed', sql.Numeric(18, 2), params.speed)
        .input('bearing', sql.Float, params.bearing)
        .input('isMock', sql.TinyInt, 0)
        .input('accuracy', sql.Float, Number(Number(params.accuracy).toFixed(3)))
        .input('fakeActive', sql.TinyInt, params?.fakeActive)
        .input('fakeLat', sql.Numeric(9, 6), params?.fakeLat)
        .input('fakeLng', sql.Numeric(9, 6), params?.fakeLng)
        .input('MCC', sql.NVarChar, params?.MCC)
        .input('MNC', sql.NVarChar, params?.MNC)
        .input('cellID', sql.BigInt, params?.cellID)
        .input('TAC', sql.Int, params?.TAC)
        .input('h3r9Id', sql.NVarChar, h3.latLngToCell(params.lat, params.lng, 9))

        .execute('Node_Api_Driver_Sync', async function (err, recordsets) {
            if (err) {
                console.log(err)
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            var freePassengers = await getFreePassenger(params?.companyCode);
            var currentTrips = await getCurrentTripsAsync(params.driverCode, params?.companyCode);
            var stationPolygon = []
            if (recordsets.recordset[0].stationCode == 0)
                stationPolygon = await getStationPolygonAsync(recordsets.recordset[0].nearStCode);
            else
                stationPolygon = await getStationPolygonAsync(recordsets.recordset[0].stationCode);

            var result = {
                ...recordsets.recordset[0],
                freePassengers: freePassengers,
                polygon: stationPolygon,
                currentTrips: currentTrips
            }

            callback(result);
        });
}

async function getFreePassenger(companyCode) {
    try {
        var res = await new sql.Request()
            .input('companyCode', sql.Int, companyCode)
            .execute('Node_Api_Driver_FreePassenger')

        return res.recordset
    } catch (e) {

    }
}
async function getCurrentTripsAsync(driverCode, companyCode) {
    try {
        var res = await new sql.Request()
            .input('driverCode', sql.Int, driverCode)
            .execute('Node_Api_Driver_Current_Trip')
        return res.recordset
    } catch (e) {

    }
}
function getCurrentTrips(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.Int, params.driverCode)
        .execute('Node_Api_Driver_Current_Trip', function (err, recordsets) {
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

async function getStationPolygonAsync(stCode) {
    try {
        var res = await new sql.Request()
            .input('stCode', sql.Int, stCode)
            .execute('Node_Api_Driver_Station_Polygon')
        return res.recordset
    } catch (e) {

    }
}
function getStationPolygon(stCode, callback, error) {
    new sql.Request()
        .input('stCode', sql.Int, stCode)
        .execute('Node_Api_Driver_Station_Polygon', function (err, recordsets) {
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


function getDefMsgs(callback, error) {
    new sql.Request()
        .input('msgType', sql.Int, 1)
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
function systemIO(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.Int, params?.driverCode)
        .input('carCode', sql.Int, params?.carCode)
        .input('smartCode', sql.Int, params?.smartCode)
        .input('companyCode', sql.Int, params?.companyCode)
        .input('status', sql.Int, params?.status)
        .execute('Node_Api_Driver_SystemIO', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            sync({
                ...params,
                isOnline: params?.status,
                lat: 0,
                lng: 0,
                speed: 0,
                bearing: 0,
                accuracy: 0,
                isMock: 0
            }, callback, error)

            // if (recordsets.returnValue == 1) {

            // } else {
            //     error("خطای برای ورود به سیستم رخ داده است");
            // }
        });
}

function stationIO(params, callback, error) {
    new sql.Request()
        .input('status', sql.Int, params.status)
        .input('stCode', sql.Int, params.stCode)
        .input('driverCode', sql.Int, params.driverCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .input('companyCode', sql.Int, params.companyCode)
        .execute('Node_Api_Driver_StationIO', function (err, recordsets) {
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
function stationTrips(params, callback, error) {
    new sql.Request()
        .input('stCode', sql.Int, params.stCode)
        .input('driverCode', sql.Int, params.driverCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .execute('Node_Api_Driver_Report_Station_Trip', function (err, recordsets) {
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
function getStationTurns(params, callback, error) {
    if (!params?.stCode) {
        new sql.Request()
            .input('driverCode', sql.Int, params?.driverCode)
            .input('carCode', sql.Int, params?.driverCode)
            .input('smartCode', sql.Int, params?.smartCode)
            .input('companyCode', sql.Int, params.companyCode)
            .input('sortType', sql.Int, params.sortType)
            .execute('Node_Api_Driver_Station_Turns', function (err, recordsets) {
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
            .input('driverCode', sql.Int, params?.driverCode)
            .input('carCode', sql.Int, params?.driverCode)
            .input('smartCode', sql.Int, params?.smartCode)
            .input('companyCode', sql.Int, params.companyCode)
            .input('stCode', sql.Int, params.stCode)
            .execute('Node_Api_Driver_Station_Turns_Details', function (err, recordsets) {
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

function getStation(params, callback, error) {
    new sql.Request()
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .input('driverCode', sql.Int, params.driverCode)
        .input('companyCode', sql.Int, params.companyCode)
        .execute('Node_Api_Driver_Station_List', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback(recordsets.recordsets[0]);
        });
}
function getTripManage(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.Int, params.driverCode)
        .input('carCode', sql.Int, params.carCode)
        .input('smartCode', sql.Int, params.smartCode)
        .execute('Node_Api_Driver_Trip_Manage', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }


            var result = recordsets.recordsets[0].map(async item => {
                var tripAddresses = await getTripAddress(item.tripCode)

                return {
                    ...item,
                    addresses: tripAddresses,
                    origin: {
                        address: item.originAddress,
                        lat: item.originLat,
                        lng: item.originLng,

                    },
                    dests: [{
                        address: item.destAddress,
                        lat: item.destLat,
                        lng: item.destLng,

                    },
                    ...(item.secondDestAddress ? [{
                        address: item.secondDestAddress,
                        lat: item.secondDestLat,
                        lng: item.secondDestLng,
                    }] : [])
                    ]
                }
            })
            Promise.all(result).then((res) => {
                callback(res);
            })

        });
}

async function getTripAddress(tripCode) {
    try {
        var res = await new sql.Request()
            .input('tripCode', sql.Int, tripCode)
            .execute('Node_Api_Driver_Trip_Addresses')
        return res.recordset
    } catch (e) {

    }
}

function getTripAvailable(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('carCode', sql.BigInt, params.carCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('natCode', sql.Char(10), params.nationalCode)
        .input('companyCode', sql.Int, params.companyCode)

        .execute('Node_Api_Driver_Trip_Available', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            var result = recordsets.recordsets[0].map(item => {
                return {
                    ...item,
                    origin: {
                        address: item.originAddress,
                        lat: item.originLat,
                        lng: item.originLng,

                    },
                    dests: [{
                        address: item.destAddress,
                        lat: item.destLat,
                        lng: item.destLng,

                    },
                    {
                        address: item.secondDestAddress,
                        lat: item.secondDestLat,
                        lng: item.secondDestLng,
                    }]
                }
            })

            callback(result);
        });
}

function tripPriceReview(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('tripCode', sql.Int, params.tripCode)
        .input('stopTime', sql.Int, params.stopTime)
        .input('extraKm', sql.Int, params.extraKm)
        .input('backToOrigin', sql.TinyInt, params.backToOrigin)
        .input('extraPassenger', sql.TinyInt, params.extraPassenger)
        .input('extraLoad', sql.TinyInt, params.extraLoad)
        .input('extraDistance', sql.Int, params.extraDistance)
        .execute('Node_Api_Driver_Trip_PriceReview', function (err, recordsets) {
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

function setSeenTrip(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.Int, params.driverCode)
        .input('tripCode', sql.Int, params.tripCode)
        .execute('Node_Api_Driver_Trip_SetSeen', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            try {
                driverAcceptNotify(params.tripCode)
            } catch (e) { }

            callback(recordsets.recordsets[0]);
        });
}

function setArrived(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.Int, params.driverCode)
        .input('tripCode', sql.Int, params.tripCode)
        .execute('Node_Api_Driver_Trip_SetArrived', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error('خطای در پردازش داده ها رخ داده است', err?.originalError?.info);

                } catch (e) {
                    error('خطای در پردازش داده ها رخ داده است', e);
                }
                return
            }

            var status = recordsets.returnValue;
            if (status == 1) {

                var result = recordsets?.recordset[0];
                if (result?.callCustomerNotifyEnable == 1) {
                    callIVR(result?.customerTel, DRV_ARVD, { tripCode: params?.tripCode })
                }
                callback();
            } else {
                error(recordsets?.recordset[0]?.msg)
            }
        });
}



function setPickUpGuest(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.Int, params.driverCode)
        .input('tripCode', sql.Int, params.tripCode)
        .execute('Node_Api_Driver_Trip_SetPickUp', function (err, recordsets) {
            // ... error checks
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

function tripSetFinished(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.BigInt, params?.driverCode)
        .input('smartCode', sql.BigInt, params?.smartCode)
        .input('carCode', sql.BigInt, params?.carCode)
        .input('natCode', sql.Char(10), params?.nationalCode)
        .input('price', sql.Numeric(18, 0), params?.price)
        .input('billPrice', sql.Numeric(18, 0), params?.billPrice)
        .input('tripCode', sql.Int, params?.tripCode)
        .input('tmCode', sql.Int, params?.tmCode)
        .input('distance', sql.Int, params?.distance)
        .input('stopTime', sql.Int, params?.stopTime)
        .input('duration', sql.Int, params?.duration)
        .input('path', sql.VarChar(sql.MAX), params?.path)
        .input('startTime', sql.DateTime2(7), new Date(params?.startTime))
        .input('incomePrice', sql.Numeric(18, 0), params?.incomePrice)
        .input('minPrice', sql.Numeric(18, 0), params?.minPrice)
        .input('increasePercent', sql.Numeric(18, 0), params?.increasePercent)
        .input('pricePerMovingMin', sql.Numeric(18, 0), params?.pricePerMovingMin)
        .input('freeDistance', sql.Int, params?.freeDistance)
        .input('freeStopTime', sql.Int, params?.freeStopTime)
        .input('freeMoveTime', sql.Int, params?.freeMoveTime)
        .input('pricePerKM', sql.Numeric(18, 0), params.pricePerKM)
        .input('movingTime', sql.Int, params?.movingTime)
        .input('pricePerStoppingMin', sql.Numeric(18, 0), params?.pricePerStoppingMin)
        .input('startLat', sql.Numeric(18, 6), params?.startLat)
        .input('startLng', sql.Numeric(18, 6), params?.startLng)
        .input('endLat', sql.Numeric(18, 6), params?.endLat)
        .input('endLng', sql.Numeric(18, 6), params?.endLng)
        .input('firstKm', sql.Int, params?.startFirstKM)
        .input('pricePerAfterKm', sql.Numeric(18, 0), params?.pricePerFirstKM)
        .input('neshanDistance', sql.Int, params?.neshanDistance)
        .input('firstPrice', sql.Numeric(18, 0), params?.firstPrice)
        .input('lastDistAddress', sql.VarChar(500), params?.lastDistAddress)
        .input('chairPosition', sql.Int, params?.chairPosition)
        .input('pauseTime', sql.Int, params?.pauseTime)
        .execute('Node_Api_Driver_Trip_SetFinished', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err.originalError);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback(recordsets.recordset[0]);
            tripFinishedNotify(recordsets.recordset[0]?.tripCode)
        });
}


function tripFinished(params, callback, error) {




    new sql.Request()
        .input('driverCode', sql.BigInt, params?.driverCode)
        .input('smartCode', sql.BigInt, params?.smartCode)
        .input('carCode', sql.BigInt, params?.carCode)
        .input('natCode', sql.Char(10), params?.nationalCode)
        .input('price', sql.Numeric(18, 0), params?.price)
        .input('tripCode', sql.Int, params?.tripCode)
        .input('distance', sql.Int, params?.distance)
        .input('stopTime', sql.Int, params?.stopTime)
        .input('duration', sql.Int, params?.duration)
        .input('path', sql.VarChar(sql.MAX), params?.path)
        .input('chairPosition', sql.Int, params?.chairPosition)
        .execute('Node_Api_Driver_Trip_Finished', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err.originalError);
                } catch (e) {
                    error(e);
                }
                return
            }

            var result = {
                ...recordsets.recordsets[1][0],
                details: recordsets.recordsets[0]
            }
            callback(result)
            tripFinishedNotify(result?.tripCode)
        });
}


function tripFinishedNotify(tripCode) {
    new sql.Request()
        .input('tripCode', sql.BigInt, tripCode)
        .execute('Node_Api_Driver_Trip_Finished_Notify', function (err, recordsets) {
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
            var smsText = result.smsText
            var smsType = result.smsType
            var customerMobile = result.customerMobile
            var customerName = result.customerName
            var driverMobile = result.driverMobile
            var carType = result.carType
            var price = result.price
            var plaque = result.plaque

            switch (smsType) {
                case 1:
                    sms.sendMessage(smsText, customerMobile)
                    break;
                case 2:
                    sms.sendTemplate('pricemessage', price, "", "", customerMobile, "", customerName)
                    break;
                default:
                    break;
            }
        });
}

function getNews(params, callback, error) {
    new sql.Request()
        .input('natCode', sql.Char(10), params.nationalCode)
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('carCode', sql.BigInt, params.carCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .execute('Node_Api_Driver_News', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback(recordsets.recordset)
        });
}

function getScoreReason(params, callback, error) {
    new sql.Request()
        .input('tripCode', sql.Int, params.tripCode)
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('carCode', sql.BigInt, params.carCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .execute('Node_Api_Driver_Trip_Score_Reason', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback(recordsets.recordset)
        });
}

function setTripScore(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('carCode', sql.BigInt, params.carCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('tripCode', sql.Int, params.tripCode)
        .input('score', sql.Int, params.tripScore)
        .execute('Node_Api_Driver_Trip_Score', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback(recordsets.recordset[0])
        });
}

async function tripAccept(params, callback, error) {

    try {
        var trip = await findTripByOldCode(params?.tripCode)
        trip = await reProcessPrice4Driver(trip?.tripUUID, params?.driverCode)
        var pricePublish = trip.pricePublish
    } catch (e) {
        console.log("trip not find for calc price", e)
    }
    new sql.Request()
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('carCode', sql.BigInt, params.carCode)
        .input('tripCode', sql.BigInt, params.tripCode)
        .input('finalPrice', sql.BigInt, pricePublish?.totalPrice)
        .input('companyCode', sql.Int, params.companyCode)
        .input('force', sql.TinyInt, params?.force)
        .execute('Node_Api_Driver_Trip_Accept_V5', function (err, recordsets) {

            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            
            var result = recordsets?.recordset[0]

            callback(result)

            if (result.status == 0) {
                // tripScheduleUpdate(params?.tripCode)

                updateDriverTripTariff2DB(
                    trip?.tripUUID,
                    params?.tripCode,
                    params?.driverCode,
                    pricePublish)
            }
        });
}


function tripDuration(params, callback, error) {
    new sql.Request()
        .input('tripCode', sql.BigInt, params.tripCode)
        .input('deviceTime', sql.BigInt, params?.deviceTime)
        .input('deviceTimeZone', sql.NVarChar, params.deviceTimeZone)
        .execute('Node_Api_Driver_Trip_Duration', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            callback(recordsets.recordset[0])
        });
}

function driverAcceptNotify(tripCode) {
    new sql.Request()
        .input('tripCode', sql.BigInt, tripCode)
        .execute('Node_Api_Driver_Trip_Accept_Notify', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    console.log(err?.originalError?.info);
                } catch (e) {
                    console.log(e);
                }
                return
            }
            var result = recordsets.recordset[0]
            var smsText = result.smsText
            var smsType = result.smsType
            var customerMobile = result.customerMobile
            var driverMobile = result.driverMobile
            var carType = result.carType
            var plaque = result.plaque
            var priceStr = result.priceStr
            var callPassengerNotify = result?.callPassengerNotify
            var surveyLink = result.surveyLink
            switch (smsType) {
                case 1:
                case 3:
                    sms.sendMessage(smsText, customerMobile)
                    break;
                case 2:
                    sms.sendTemplate('carinfo', carType, plaque, driverMobile, customerMobile, surveyLink, priceStr)
                    break;
                case 4:
                    sms.sendTemplate('carinfo2', carType, plaque, driverMobile, customerMobile, surveyLink, priceStr)
                    break;
                default:
                    break;
            }

            console.log("driver send Notify : ", tripCode, callPassengerNotify, customerMobile)
            try {
                if (callPassengerNotify == 1) {
                    callIVR(customerMobile, DRV_SEND, { tripCode: tripCode })
                }
            } catch (e) {
                console.log(e)
            }
        });
}

function getTripHistory(params, callback, error) {

    new sql.Request()
        .input('carCode', sql.BigInt, params.carCode)
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('natCode', sql.Char(10), params.nationalCode)
        .execute('Node_Api_Driver_Trip_History', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            var result = recordsets.recordsets[0].map(item => {
                return {
                    ...item,
                    origin: {
                        address: item.originAddress,
                        lat: item.originLat,
                        lng: item.originLng,

                    },
                    dests: [{
                        address: item.destAddress,
                        lat: item.destLat,
                        lng: item.destLng,

                    },
                    {
                        address: item.secondDestAddress,
                        lat: item.secondDestLat,
                        lng: item.secondDestLng,
                    }]
                }
            })

            callback(result);
        });
}

function taxiMeterStart(params, callback, error) {
    new sql.Request()
        .input('natCode', sql.VarChar(10), params.nationalCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('carCode', sql.BigInt, params.carCode)
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('gender', sql.SmallInt, params.gender)
        .input('tariffCode', sql.Int, params.tariffCode)
        .input('chairPosition', sql.Int, params.chairPosition)
        .input('tripType', sql.Int, params.tripType)
        .execute('Node_Api_Driver_TaxiMeter_Start', function (err, recordsets) {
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

function getTaxiMeterHistory(params, callback, error) {

    new sql.Request()
        .input('carCode', sql.BigInt, params.carCode)
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('natCode', sql.Char(10), params.nationalCode)
        .execute('Node_Api_Driver_TaxiMeter_History', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }


            callback(recordsets.recordsets[0]);
        });
}

function getTaxiMeterTariff(params, callback, error) {

    new sql.Request()
        .input('carCode', sql.BigInt, params.carCode)
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('natCode', sql.Char(10), params.nationalCode)
        .execute('Node_Api_Driver_TaxiMeter_Tariff', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }


            callback(recordsets.recordsets[0]);
        });
}



function taxiMeterEnd(params, callback, error) {
    params.trips.forEach(element => {
        var p = {
            ...element,
            ...params
        }
        asyncTaxiMeterEnd(p)
    });
    callback();
    return
}

async function asyncTaxiMeterEnd(params) {
    try {
        await new sql.Request()
            .input('natCode', sql.Char(10), params?.nationalCode)
            .input('smartCode', sql.BigInt, params?.smartCode)
            .input('driverCode', sql.BigInt, params.driverCode)
            .input('carCode', sql.BigInt, params?.carCode)
            .input('tmCode', sql.Int, params?.tmCode)
            .input('path', sql.VarChar(sql.MAX), params?.path)
            .input('startLat', sql.Numeric(18, 6), params?.startLat)
            .input('startLng', sql.Numeric(18, 6), params?.startLng)
            .input('endLat', sql.Numeric(18, 6), params?.endLat)
            .input('endLng', sql.Numeric(18, 6), params?.endLng)
            .input('price', sql.Int, params?.price)
            .input('distance', sql.Int, params?.distance)
            .input('stopTime', sql.Int, params?.stopTime)
            .input('movingTime', sql.Int, params?.movingTime)
            .input('pauseTime', sql.Int, params?.pauseTime)
            .input('chairPosition', sql.Int, params?.chairPosition)
            .execute('Node_Api_Driver_TaxiMeter_End');
        return 1;
    } catch (e) {
        return 0
    }
}

function taxiMeterCancel(params, callback, error) {
    params.trips.forEach(element => {
        var p = {
            ...element,
            ...params
        }
        asyncTaxiMeterCancel(p)
    });
    callback();
    return
}

async function asyncTaxiMeterCancel(params) {

    try {
        await new sql.Request()
            .input('natCode', sql.Char(10), params?.nationalCode)
            .input('smartCode', sql.BigInt, params?.smartCode)
            .input('driverCode', sql.BigInt, params.driverCode)
            .input('carCode', sql.BigInt, params?.carCode)
            .input('tmCode', sql.Int, params?.tmCode)
            .input('path', sql.VarChar(sql.MAX), params?.path)
            .input('startLat', sql.Numeric(18, 6), params?.startLat)
            .input('startLng', sql.Numeric(18, 6), params?.startLng)
            .input('endLat', sql.Numeric(18, 6), params?.endLat)
            .input('endLng', sql.Numeric(18, 6), params?.endLng)
            .input('price', sql.Int, params?.price)
            .input('distance', sql.Int, params?.distance)
            .input('stopTime', sql.Int, params?.stopTime)
            .input('movingTime', sql.Int, params?.movingTime)
            .input('pauseTime', sql.Int, params?.pauseTime)
            .input('chairPosition', sql.Int, params?.chairPosition)
            .execute('Node_Api_Driver_TaxiMeter_Cancel');
        return 1;
    } catch (e) {
        return 0
    }
}

function addCreditInfo(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.Int, basic.currentUser.driverCode)
        .input('carCode', sql.Int, basic.currentUser.carCode)
        .input('smartCode', sql.Int, basic.currentUser.smartCode)
        .input('price', sql.Int, params.price)
        .input('cardNumber', sql.NVarChar, params.cardNumber)
        .input('trackingCode', sql.NVarChar, params.trackingCode)
        .input('bankName', sql.NVarChar, params.bankName)
        .input('desc', sql.NVarChar, params.desc)

        .execute('NodeApi_Driver_Credit_Insert', function (err, recordsets) {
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

var GetDocDetails = (carCode, docTypeId) => {
    return new Promise((resolve, reject) => {
        new sql.Request()
            .input('CarCode', sql.Int, carCode)
            .input('DocTypeId', sql.Int, docTypeId)
            .execute('NodeApi_Driver_DocDetails_View', function (err, recordsets) {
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

function GetDocument(params, callback, error) {
    new sql.Request()
        .input('CarCode', sql.Int, params.carCode)
        .input('DriverCode', sql.Int, params.driverCode)
        .input('SmartCode', sql.Int, params.smartCode)
        .execute('NodeApi_Driver_DocHeaders_View', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err);
                } catch (e) {
                    error(e);
                }
                return
            }

            var res = recordsets.recordset.map(element => {
                return GetDocDetails(params.carCode, element.id)
                    .then(res => {
                        return { ...element, fields: res }
                    })
            })

            Promise.all(res).then(res => {
                callback(res)
            }).catch(err => {
                error(err);
            })
        });
}

function InsertDocument(params, callback, error) {
    const table = new sql.Table();
    table.columns.add("Value", sql.NVarChar(500));
    table.columns.add("Id", sql.Int);

    params.fields.forEach(element => {
        table.rows.add(element.value, element.id);
    });

    new sql.Request()
        .input('DocTypeId', sql.Int, params.docTypeId)
        .input('DocFields', table)
        .input('CarCode', sql.Int, params.carCode)
        .input('DriverCode', sql.Int, params.driverCode)
        .input('SmartCode', sql.Int, params.smartCode)
        .execute('NodeApi_Driver_DocDetails_Insert', function (err, recordsets) {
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

function getTripActive(params, callback, error) {

    new sql.Request()
        .input('carCode', sql.Int, basic.currentUser.carCode)
        .input('driverCode', sql.Int, basic.currentUser.driverCode)
        .input('smartCode', sql.Int, basic.currentUser.smartCode)
        .execute('NodeApi_Driver_TripActive_View', function (err, recordsets) {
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

var GetTripAddress = (tripCode) => {
    return new Promise((resolve, reject) => {
        new sql.Request()
            .input('tripCode', sql.Int, tripCode)
            .execute('NodeApi_Driver_TripAddress_View', function (err, recordsets) {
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

function getTripDetails(params, callback, error) {
    new sql.Request()
        .input('tripCode', sql.Int, params.tripCode)
        .execute('NodeApi_Driver_TripDetails_View', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err);
                } catch (e) {
                    error(e);
                }
                return
            }

            GetTripAddress(params.tripCode).then(addresses => {
                var res = {
                    ...recordsets.recordset[0],
                    addresses: addresses
                }
                callback(res)
            }).catch(err => {
                error(err);
            })
        });
}

function tripPUG(params, callback, error) {
    new sql.Request()
        .input('tripCode', sql.Int, params.tripCode)
        .execute('NodeApi_Driver_PUG', function (err, recordsets) {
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

function getTripFree(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.Int, basic.currentUser.driverCode)
        .execute('NodeApi_Driver_TripFree_View', function (err, recordsets) {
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



function getMessage(params, callback, error) {
    new sql.Request()
        .input('userCode', sql.Int, basic.currentUser.driverCode)
        .input('carCode', sql.Int, basic.currentUser.carCode)
        .execute('NodeApi_Driver_Message_View', function (err, recordsets) {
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

function addMessage(params, callback, error) {
    new sql.Request()
        .input('Taxicode', sql.Int, basic.currentUser.driverCode)
        .input('carCode', sql.Int, basic.currentUser.carCode)
        .input('Message', sql.NVarChar, params.message)
        .execute('NodeApi_Driver_Message_Insert', function (err, recordsets) {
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

function addSOS(params, callback, error) {
    new sql.Request()
        .input('taxiCode', sql.Int, basic.currentUser.driverCode)
        .execute('NodeApi_Driver_SOS_Insert', function (err, recordsets) {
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

function getScore(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.Int, basic.currentUser.driverCode)
        .input('carCode', sql.Int, basic.currentUser.carCode)
        .input('smartCode', sql.Int, basic.currentUser.smartCode)
        .execute('NodeApi_Driver_Score_View', function (err, recordsets) {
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

function getEarningWeek(callback, error) {
    new sql.Request()
        .input('driverCode', sql.Int, basic.currentUser.driverCode)
        .execute('NodeApi_Driver_EarningThisWeek_View', function (err, recordsets) {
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

function updateImageProfile(params, callback, error) {
    new sql.Request()
        .input('smartCode', sql.Int, basic.currentUser.smartCode)
        .input('streamId', sql.NVarChar(100), params.streamId)
        .execute('NodeApi_Driver_Image_Update', function (err, recordsets) {
            // ... error checks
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

function pushDriverHandler(callback, error) {
    new sql.Request()
        .execute('Node_Driver_PushHandler', function (err, recordsets) {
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

function addDriverLeave(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.Int, params.driverCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .execute('Node_Api_Driver_Leave', function (err, recordsets) {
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

function crashReport(params, callback, error) {
    new sql.Request()
        .input('stackTrace', sql.NVarChar, params?.STACK_TRACE)
        .input('message', sql.NVarChar, JSON.stringify(params))
        .input('userCode', sql.Int, params?.CUSTOM_DATA?.taxiCode)
        .input('packageName', sql.NVarChar, params?.PACKAGE_NAME)
        .input('appVersion', sql.Int, params?.APP_VERSION_CODE)
        .input('osVersion', sql.Int, params?.ANDROID_VERSION)
        .input('brand', sql.NVarChar, params?.BRAND)
        .input('product', sql.NVarChar, params?.PRODUCT)
        .execute('Node_Api_CrashReport', function (err, recordsets) {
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

function getDirectPaymentHistory(params, callback, error) {

    new sql.Request()
        .input("tripUUID", sql.UniqueIdentifier, params.uuid)
        .input('driverCode', sql.Int, params.driverCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .execute("Node_Api_Driver_DirectPayment_History", function (err, recordsets) {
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

function getTurnover(params, callback, error) {

    new sql.Request()
        .input("natCode", sql.VarChar(10), params.nationalCode)
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('carCode', sql.BigInt, params.carCode)
        .execute("Node_Api_Driver_Turnover", function (err, recordsets) {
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

function getFinancialInfo(params, callback, error) {
    new sql.Request()
        .input("natCode", sql.NVarChar(10), params.nationalCode)
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('carCode', sql.BigInt, params.carCode)
        .execute("Node_Api_Driver_Payment_Parameters", function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return;
            }

            getDriverTurnOver(params).then(turnover => {
                var res = {
                    ...recordsets.recordset[0],
                    turnover: turnover
                }
                callback(res)
            }).catch(err => {
                error(err);
            })
        });
}

var getDriverTurnOver = (params) => {
    return new Promise((resolve, reject) => {
        new sql.Request()
            .input("natCode", sql.NVarChar(10), params.nationalCode)
            .input('driverCode', sql.BigInt, params.driverCode)
            .input('smartCode', sql.BigInt, params.smartCode)
            .input('carCode', sql.BigInt, params.carCode)
            .execute('Node_Api_Driver_Turnover', function (err, recordsets) {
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

function getFinalPrice(params, callback, error) {

    new sql.Request()
        .input("natCode", sql.VarChar(10), params.nationalCode)
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('carCode', sql.BigInt, params.carCode)
        .input('tripCode', sql.Int, params.tripCode)
        .input('price', sql.Int, params.price)
        .input('stopTime', sql.Int, params.stopTime)
        .input('distance', sql.Int, params.distance)
        .input('path', sql.NVarChar, params.path)
        .execute("Node_Api_Driver_GetFinalPrice", function (err, recordsets) {
            if (err) {
                try {
                    error('خطای در پردازش داده ها رخ داده است', err?.originalError?.info);
                } catch (e) {
                    error('خطای در پردازش داده ها رخ داده است', e);
                }
                return;
            }

            if (recordsets.recordset[0]?.status == 1) {
                callback(recordsets.recordset[0]);
            } else {
                error(recordsets.recordset[0].msg, recordsets.recordset[0]);
            }
        });
}

function getInPersonInfo(params, callback, error) {

    new sql.Request()
        .input('tel', sql.NVarChar(11), params.tel)
        .input('driverCode', sql.BigInt, params.driverCode)
        .execute("Node_Api_Driver_InPerson_Info", function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return;
            }

            if (recordsets.recordset[0]?.status == 1) {
                callback(recordsets.recordset[0]);
            } else {
                error(recordsets.recordset[0]?.msg)
            }
        });
}

function getReportSummary(params, callback, error) {
    new sql.Request()
        .input("natCode", sql.VarChar(10), params.nationalCode)
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('carCode', sql.BigInt, params.carCode)
        .input('startDate', sql.NVarChar(100), params.startDate)
        .input('endDate', sql.NVarChar(100), params.endDate)
        .execute("Node_Api_Driver_Report_Summary", function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return;
            }
            getReportIncome(params, (lastWeek) => {
                var res = {
                    ...recordsets.recordset[0],
                    lastWeek: lastWeek
                }
                callback(res);
            }, (e) => {
                error(e);
            })
        });
}

function getReportIncome(params, callback, error) {
    new sql.Request()
        .input("natCode", sql.VarChar(10), params.nationalCode)
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('carCode', sql.BigInt, params.carCode)
        .input('startDate', sql.NVarChar(100), params.startDate)
        .input('endDate', sql.NVarChar(100), params.endDate)
        .execute("Node_Api_Driver_Report_DailyIncome", function (err, recordsets) {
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

function insertInPersonTrip(params, callback, error) {
    new sql.Request()
        .input('custName', sql.NVarChar(100), params.custName)
        .input('ostName', sql.NVarChar(150), params.stName)
        .input("ostcode", sql.Int, params.stCode)
        .input('dAddress', sql.NVarChar(200), params.destAddress)
        .input('oAddress', sql.NVarChar(200), params.originAddress)
        .input('mobile', sql.NVarChar(11), params.mobile)
        .input('isFreeRoute', sql.Int, params.isFreeRoute)
        .input('driverCode', sql.Int, params.driverCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .execute("Node_Api_Driver_InPerson_Insert", function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return;
            }
            callback();
        });
}

function requestSepPayment(params, merchantId, callback, error) {
    new sql.Request()
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('amount', sql.Int, params.amount)
        .input('merchantId', sql.NVarChar(100), merchantId)
        .execute("Node_Api_Driver_Payment_Sep_Request", function (err, recordsets) {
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
function requestSepPGPayment(params, merchantId, callback, error) {
    new sql.Request()
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('amount', sql.Int, params.amount)
        .input('merchantId', sql.NVarChar(100), merchantId)
        .execute("Node_Api_Driver_Payment_Sep_PG_Request", function (err, recordsets) {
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

function getTripCancelReason(params, callback, error) {

    new sql.Request()
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('tripCode', sql.Int, params.tripCode)
        .execute("Node_Api_Driver_Trip_Cancel_Reason", function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return;
            }
            callback({ reasons: recordsets.recordsets[0], ...recordsets.recordsets[1][0] });
        });
}
function cancelTrip(params, callback, error) {

    new sql.Request()
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .input('tripCode', sql.Int, params.tripCode)
        .input('cancelType', sql.Int, params.cancelType)
        .execute("Node_Api_Driver_Trip_Cancel", function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return;
            }
            try {
                callback(recordsets.recordset[0]);
            } catch (e) {
                callback();
            }
        });
}
function cancelTripCheck(params, callback, error) {

    new sql.Request()
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('tripCode', sql.Int, params.tripCode)
        .input('cancelType', sql.Int, params.cancelType)
        .execute("Node_Api_Driver_Trip_Cancel_Check", function (err, recordsets) {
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

function addSupportReq(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.Int, params.driverCode)
        .input('carCode', sql.Int, params.carCode)
        .input('smartCode', sql.Int, params.smartCode)
        .execute("Node_Api_Driver_Support_Request", function (err, recordsets) {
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

function requestSOS(params, callback, error) {

    new sql.Request()
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('carCode', sql.BigInt, params.carCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('lat', sql.Numeric(18, 6), params?.lat)
        .input('lng', sql.Numeric(18, 6), params?.lng)
        .execute("Node_API_Driver_SOS", function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return;
            }
            callback();
        });
}


function addCard2Card(params, callback, error) {
    new sql.Request()
        .input("natCode", sql.NVarChar(10), params.nationalCode)
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('carCode', sql.BigInt, params.carCode)
        .input('last4CardNum', sql.Int, params.last4CardNum)
        .input('trackingCode', sql.NVarChar, params.trackingCode)
        .input('bankName', sql.NVarChar, params.bankName)
        .input('amount', sql.Numeric(18, 0), params.amount)
        .input('desc', sql.NVarChar, params.desc)
        .execute("Node_Api_Driver_Payment_Card2Card", function (err, recordsets) {
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return;
            }

            callback()
        });
}
function getShortcutApps(params, callback, error) {
    new sql.Request()
        .input('driverCode', sql.Int, params.driverCode)
        .execute('Node_Api_Driver_ShortcutApps', function (err, recordsets) {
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
function getContacts(params, callback, error) {
    new sql.Request()
        .input("natCode", sql.NVarChar(10), params.nationalCode)
        .input('driverCode', sql.BigInt, params.driverCode)
        .input('smartCode', sql.BigInt, params.smartCode)
        .input('carCode', sql.BigInt, params.carCode)

        .execute('Node_Api_Driver_Contacts', function (err, recordsets) {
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
function updateIBAN(params, callback, error) {
    new sql.Request()
        .input("driverCode", sql.NVarChar, params.driverCode)
        .input("smartCode", sql.NVarChar, params.smartCode)
        .input("carCode", sql.NVarChar, params.carCode)
        .input('iban', sql.NVarChar, params.iban)
        .execute('Node_Api_Driver_IBAN_Update', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            if (recordsets?.recordset[0]?.status > 0) {
                callback(recordsets.recordset);

            } else {
                error('اطلاعات وارد شده اشتباه است');

            }
        });
}

function updateIBANRequest(params, callback, error) {
    new sql.Request()
        .input("nationalCode", sql.NVarChar, params.natCode)
        .input('iban', sql.NVarChar, params.iban)
        .input('accountName', sql.NVarChar, params.accountName)
        .execute('Node_Api_Driver_IBAN_Request', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            let status = recordsets?.recordset[0]?.status
            let msg = recordsets?.recordset[0]?.msg
            if (status == 1) {
                callback({ status: true, verify: false, msg: msg });
            } else if (status == 2) {
                let verifyCode = recordsets?.recordset[0]?.verifyCode
                let phoneNumberHashed = recordsets?.recordset[0]?.phoneNumberHashed
                let receptor = recordsets?.recordset[0]?.phoneNumber
                sms.sendSmsVerify(verifyCode, receptor, "")
                let msg = "کد تایید برای شماره " + phoneNumberHashed + " ارسال شد."
                callback({ status: true, verify: true, msg: msg });
            } else {
                let msg = recordsets?.recordset[0]?.msg
                callback({ status: false, msg: msg });
            }
        });
}
function updateIBANVerify(params, callback, error) {


    new sql.Request()
        .input("nationalCode", sql.NVarChar, params.natCode)
        .input('verifyCode', sql.NVarChar, params.verifyCode)
        .execute('Node_Api_Driver_IBAN_Verify', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }

            let status = recordsets?.recordset[0]?.status
            let msg = recordsets?.recordset[0]?.msg
            if (status == 1) {
                callback({ status: true, msg: msg });
            } else {
                callback({ status: false, msg: msg });
            }
        });
}
function changeAutoAcceptStatus(params, callback, error) {
    new sql.Request()
        .input("driverCode", sql.Int, params.driverCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .input('autoAcceptStatus', sql.Int, params.autoAcceptStatus)
        .execute('Node_Api_Driver_AutoAccept_ChangeStatus', function (err, recordsets) {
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
function setWrongStCode(params, callback, error) {
    new sql.Request()
        .input("driverCode", sql.Int, params.driverCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .input('tripCode', sql.Int, params.tripCode)
        .input('suggestStCode', sql.Int, params.suggestStCode)
        .execute('Node_Api_Driver_Trip_Wrong_St', function (err, recordsets) {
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
function getDriverPerformance(params, callback, error) {
    new sql.Request()
        .input("driverCode", sql.Int, params.driverCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .execute('Node_Api_Driver_Performance', function (err, recordsets) {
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

function getDriverFeedback(params, callback, error) {
    new sql.Request()
        .input("driverCode", sql.Int, params.driverCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .execute('Node_Api_Driver_Feedback', function (err, recordsets) {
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

function getDriverAccessibility(params, callback, error) {
    new sql.Request()
        .input("driverCode", sql.Int, params.driverCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .execute('Node_Api_Driver_Accessibility_Get', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback({ ...recordsets.recordsets[0][0], accessibilityOwner: recordsets.recordsets[1] });
        });
}
function updateAccessibility(params, callback, error) {
    new sql.Request()
        .input("driverCode", sql.Int, params.driverCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .input('accessibilityCode', sql.Int, params.accessibilityCode)
        .input('isEnable', sql.TinyInt, params.status)
        .execute('Node_Api_Driver_Accessibility_Update', function (err, recordsets) {
            // ... error checks
            if (err) {
                try {
                    error(err?.originalError?.info);
                } catch (e) {
                    error(e);
                }
                return
            }
            callback({ status: 1, msg: "" });
        });
}
function editDrvBirthday(params, callback, error) {
    new sql.Request()
        .input("driverCode", sql.Int, params.driverCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .input('birthday', sql.NVarChar, params.birthday)
        .execute('Node_Api_Driver_Profile_Birthday_Update', function (err, recordsets) {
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
function editDrvMobile(params, callback, error) {
    new sql.Request()
        .input("driverCode", sql.Int, params.driverCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .input('mobile', sql.NVarChar, params.mobile)
        .execute('Node_Api_Driver_Profile_Mobile_Update', function (err, recordsets) {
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
function verifyDrvMobile(params, callback, error) {
    new sql.Request()
        .input("driverCode", sql.Int, params.driverCode)
        .input('smartCode', sql.Int, params.smartCode)
        .input('carCode', sql.Int, params.carCode)
        .input('mobile', sql.NVarChar, params.mobile)
        .input('verifyCode', sql.NVarChar, params.verifyCode)
        .execute('Node_Api_Driver_Profile_Mobile_Verify', function (err, recordsets) {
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

    requestSepPayment: requestSepPayment,
    requestSepPGPayment: requestSepPGPayment,
    getFinalPrice: getFinalPrice,
    getDirectPaymentHistory: getDirectPaymentHistory,
    crashReport: crashReport,
    login: login,
    verify: verify,
    checkApp: checkApp,
    getBasicInfo: getBasicInfo,
    blockedApps: blockedApps,
    GetDocument: GetDocument,
    InsertDocument: InsertDocument,
    systemIO: systemIO,
    addCreditInfo: addCreditInfo,
    getStation: getStation,
    stationIO: stationIO,
    sync: sync,
    getContacts: getContacts,
    getTripDetails: getTripDetails,
    getTripActive: getTripActive,
    getTripFree: getTripFree,
    getTripHistory: getTripHistory,
    tripPUG: tripPUG,
    addMessage: addMessage,
    getMessage: getMessage,
    addSOS: addSOS,
    getScore: getScore,
    pushDriverHandler: pushDriverHandler,
    getTurnover: getTurnover,
    updateImageProfile: updateImageProfile,
    getTripManage: getTripManage,
    setSeenTrip: setSeenTrip,
    setArrived: setArrived,
    setPickUpGuest: setPickUpGuest,
    taxiMeterStart: taxiMeterStart,
    taxiMeterEnd: taxiMeterEnd,
    getNews: getNews,
    getTripAvailable: getTripAvailable,
    tripAccept: tripAccept,
    tripSetFinished: tripSetFinished,
    getTaxiMeterHistory: getTaxiMeterHistory,
    taxiMeterCancel: taxiMeterCancel,
    getTaxiMeterTariff: getTaxiMeterTariff,
    getFinancialInfo: getFinancialInfo,
    getInPersonInfo: getInPersonInfo,
    insertInPersonTrip: insertInPersonTrip,
    getStationTurns: getStationTurns,
    getReportSummary: getReportSummary,
    getReportIncome: getReportIncome,
    stationTrips: stationTrips,
    driverAcceptNotify: driverAcceptNotify,
    getTripCancelReason: getTripCancelReason,
    cancelTrip: cancelTrip,
    requestSOS: requestSOS,
    getShortcutApps: getShortcutApps,
    addCard2Card: addCard2Card,
    getDefMsgs,
    getStationPolygonAsync,
    getStationPolygon,
    tripPriceReview,
    cancelTripCheck,
    addSupportReq,
    updateIBAN,
    changeAutoAcceptStatus,
    getCurrentTrips,
    setWrongStCode,
    getDriverPerformance,
    updateAccessibility,
    getDriverAccessibility,
    editDrvBirthday,
    verifyDrvMobile,
    editDrvMobile,
    getDriverFeedback,
    tripFinished,
    setTripScore,
    getScoreReason,
    tripDuration,
    addDriverLeave,
    updateIBANRequest,
    updateIBANVerify
}


