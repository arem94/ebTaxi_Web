var sql = require('mssql');
const { default: axios } = require('axios');
const log = require('../../helper/log');
const neshan = require('../geography/neshan');

async function passengerCheck(params) {
    try {
        var result = await new sql.Request()
            .input('tel', sql.NVarChar, params?.tel)
            .input('mobile', sql.NVarChar, params?.mobile)
            .input('custName', sql.NVarChar, params?.custName)
            .input('force', sql.TinyInt, params?.force)
            .input('formData', sql.NVarChar, JSON.stringify(params))
            .input('opCode', sql.Int, params?.opCode)
            .execute('Node_Api_Operator_Passenger_Check')

        return result?.recordset[0];
    } catch (error) {
        console.log(error)
        return null;
    }
}

async function calcDistanceAndDuration(addresses) {
    if (addresses?.length > 1) {

        var values = await neshan.directionNearAsync(addresses, true)
        if (values.status) {
            const result = addresses?.map((address, index) => ({
                ...address,
                distance: index === 0 ? 0 : (values?.legs[index - 1].distance ?? 0),
                duration: index === 0 ? 0 : (values?.legs[index - 1].duration ?? 0),
                traffic: index === 0 ? 0 : (values?.legs[index - 1].traffic ?? 0)
            }));
            return [result, values];
        }
        else {
            const result = addresses?.map((address, index) => ({
                ...address,
                distance: 0,
                duration: 0,
                traffic: 0
            }));
            return [result, {
                routePath: null,
                distance: 0,
                duration: 0,
                traffic: 0
            }];
        }
    } else {
        const result = addresses?.map((address, index) => ({
            ...address,
            distance: 0,
            duration: 0,
            traffic: 0
        }));
        return [result, {
            routePath: null,
            distance: 0,
            duration: 0,
            traffic: 0
        }];
    }
}

async function createAddressTable(addresses) {
    const table = new sql.Table();
    table.columns.add("rowId", sql.Int);
    table.columns.add("fullAddress", sql.NVarChar(500));
    table.columns.add("findAddress", sql.NVarChar(500));
    table.columns.add("lat", sql.Numeric(18, 6));
    table.columns.add("lng", sql.Numeric(18, 6));
    table.columns.add("neighbourhood", sql.NVarChar(50));
    table.columns.add("nLat", sql.Numeric(18, 6));
    table.columns.add("nLng", sql.Numeric(18, 6));
    table.columns.add("cityName", sql.NVarChar(50));
    table.columns.add("h3r9Id", sql.NVarChar(20));
    table.columns.add("distance", sql.Int);
    table.columns.add("duration", sql.Int);
    table.columns.add("traffic", sql.Int);
    table.columns.add("phoneNumber", sql.NVarChar(11));
    table.columns.add("addressCode", sql.Int);
    table.columns.add("description", sql.NVarChar(200));

    addresses?.forEach((element, i) => {
        table.rows.add(
            i + 1,
            element?.fullAddress,
            element?.findAddress,
            Number(element?.lat) || 0,
            Number(element?.lng) || 0,
            element?.neighbourhood,
            Number(element?.nLat) || 0,
            Number(element?.nLng) || 0,
            element?.cityName,
            element?.h3r9Id,
            element?.distance ?? 0,
            element?.duration ?? 0,
            element?.traffic ?? 0,
            element?.phoneNumber,
            element?.addressCode ?? null,
            element?.phoneNumber

        );

    });

    return table;
}

async function insertIntoDB(trip) {
    try {
        var result = await new sql.Request()
            .input('addresses', trip?.addressesTable)
            .input('tel', sql.NVarChar, trip?.tel)
            .input('mobile', sql.NVarChar, trip?.mobile)
            .input('custName', sql.NVarChar, trip?.custName)
            .input('tripType', sql.TinyInt, trip?.tripType)
            .input('freeRoute', sql.TinyInt, trip?.freeRoute)

            .input('stopTime', sql.Int, trip?.stopTime)
            .input('payType', sql.Int, trip?.payType)
            .input('carType', sql.Int, trip?.carType)
            .input('opCode', sql.Int, trip?.opCode)
            .input('price', sql.Numeric, trip?.price)

            .input('tripCount', sql.Int, trip?.tripCount)
            .input('permanentDesc', sql.NVarChar, trip?.pDesc)
            .input('desc', sql.NVarChar, trip?.desc)
            .input('voipId', sql.NVarChar, trip?.voipId)
            .input('minFare', sql.Int, trip?.minFare)

            .input('extraFare', sql.Int, trip?.extraFare)
            .input('backToOrigin', sql.TinyInt, trip?.backToOrigin)
            .input('extraPassenger', sql.Int, trip?.extraPassenger)
            .input('extraLoad', sql.Int, trip?.extraLoad)
            .input('extraKm', sql.Int, trip?.extraKm)

            .input('taxiCode', sql.NVarChar, trip?.taxiCode)
            .input('force', sql.TinyInt, trip?.force)
            .input('discountPercent', sql.BigInt, trip?.discountPercent)
            .input('discountMaxPrice', sql.Int, trip?.discountMaxPrice)
            .input('discountCode', sql.BigInt, trip?.discountCode)

            .input('gender', sql.Int, trip?.gender)
            .input('accessibilities', sql.NVarChar, trip?.accessibilities)
            .input('accessibilitiesStr', sql.NVarChar, trip?.accessibilitiesStr)
            .input('moshCode', sql.Int, trip?.moshCode)

            .input('distance', sql.Int, trip?.totalDistance)
            .input('duration', sql.Int, trip?.totalDuration)
            .input('traffic', sql.Int, trip?.totalTraffic)
            .input('routePath', sql.NVarChar, trip?.routePath)
            .input('checkId', sql.Int, trip?.checkId)
            .input('routeSummary', sql.NVarChar, trip?.routeSummary)
            .execute('Node_Api_Operator_Trip_Insert_V4')

        console.log("TRIP_INSERT", result?.returnValue)


        if (result?.recordset?.length > 0) {
            return null;
        } else {
            return trip;
        }
    } catch (error) {
        console.log("TRIP_INSERT ERROR", result?.returnValue, error)
        return trip;
    }

}

function getDistance(lat1, lon1, lat2, lon2) {
    const R = 6371; // شعاع زمین بر حسب کیلومتر
    const toRad = (deg) => (deg * Math.PI) / 180;

    const dLat = toRad(lat2 - lat1);
    const dLon = toRad(lon2 - lon1);

    const a =
        Math.sin(dLat / 2) * Math.sin(dLat / 2) +
        Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) *
        Math.sin(dLon / 2) * Math.sin(dLon / 2);

    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));


    const distanceKm = R * c; // فاصله بر حسب کیلومتر
    return distanceKm * 1000; // تبدیل به متر
}

function addressCasted(addresses) {
    try {
        //باب الجواد
        var addresses = addresses.map((item, index) => {
            if (getDistance(item?.lat, item?.lng, 36.2880109237874, 59.60878731203374) < 430) {
                return {
                    ...item
                    , lat: 36.2909184519598
                    , lng: 59.606371068095655
                };

            }
            return item;
        })
        //شیرازی
        var addresses = addresses.map((item, index) => {
            if (getDistance(item?.lat, item?.lng, 36.291111475300994, 59.614357402393466) < 250) {
                return {
                    ...item
                    , lat: 36.29141793903962
                    , lng: 59.612841804980974
                };

            }
            return item;
        })


        //میدان پارک
        var addresses = addresses.map((item, index) => {
            if (getDistance(item?.lat, item?.lng, 36.31508665237773, 59.54056807562972) < 100) {
                return {
                    ...item
                    , lat: 36.315253205903886
                    , lng: 59.541162340111015
                };

            }
            return item;
        })


        //میدان تلویزیون
        var addresses = addresses.map((item, index) => {
            if (getDistance(item?.lat, item?.lng, 36.28619398164402, 59.55616289986207) < 100) {
                return {
                    ...item
                    , lat: 36.28584621671153
                    , lng: 59.55708739533628
                };

            }
            return item;
        })

        //میدان حافظ
        var addresses = addresses.map((item, index) => {
            if (getDistance(item?.lat, item?.lng, 36.2558567301932, 59.598687229343994) < 100) {
                return {
                    ...item
                    , lat: 36.255301387087044
                    , lng: 59.598217674384586
                };

            }
            return item;
        })

        //میدان فجر
        var addresses = addresses.map((item, index) => {
            if (getDistance(item?.lat, item?.lng, 36.31155043833698, 59.653441444137286) < 100) {
                return {
                    ...item
                    , lat: 36.3113235139172
                    , lng: 59.652565323215214
                };

            }
            return item;
        })

        //میدان آب
        var addresses = addresses.map((item, index) => {
            if (getDistance(item?.lat, item?.lng, 36.283810957235744, 59.61213703524564) < 100) {
                return {
                    ...item
                    , lat: 36.27888585180824
                    , lng: 59.60793021095671
                };

            }
            return item;
        })
    } catch (e) {

    }
    return addresses;
}

function revertLatLngToOriginal(originalAddresses, processedAddresses) {
    var revertedAddresses = processedAddresses?.map((item, index) => {
        return {
            ...item,
            lat: originalAddresses[index]?.lat,
            lng: originalAddresses[index]?.lng
        }
    })

    return revertedAddresses;
}

async function tripProcessing(params) {

    var addressCasted1 = addressCasted(params?.addresses)
    var [addresses, routeResult] = await calcDistanceAndDuration(addressCasted1)
    var addresses2 = revertLatLngToOriginal(params?.addresses, addresses)

    var addressesTable = await createAddressTable(addresses2)
    var totalDistance = routeResult?.distance;
    var totalDuration = routeResult?.duration + (routeResult?.duration / 100 * 35);
    var totalTraffic = routeResult?.traffic + (routeResult?.traffic / 100 * 25);
    var totalSummary = routeResult?.totalSummary;
    var trip = { ...params, addressesTable, addresses2, totalDistance, totalDuration, totalTraffic, routePath: routeResult.routePath, routeSummary: totalSummary,tripCode : params?.tripCode }
    return trip
}

async function insertTrip(params, callback, error) {
    var pCheck = await passengerCheck(params)
    // بررسی مشترک جهت قل بودن

    if (pCheck == null) {
        error("خطای در پردازش داده ها به وجود امده است")
        return
    }

    params = { ...params, checkId: pCheck?.checkId }
    if (pCheck?.status == 1) {
        if (pCheck?.WIR == 0)
            callback(pCheck);
    } else {
        callback(pCheck);
        return;
    }

    var trip = await tripProcessing(params)

    let maxRetryCount = 5
    let tryAgainCount = 0;
    while (trip != null && tryAgainCount < maxRetryCount) {
        try {
            trip = await insertIntoDB(trip);

            if (trip === null) {
                log.green('TRIP_INSERT', params?.tel, "Insert successful")
                if (pCheck?.WIR == 1) {
                    callback(pCheck);
                }
                break; // عملیات موفق بود، از حلقه خارج شو
            } else {
                tryAgainCount++;
                log.yellow('TRIP_INSERT', params?.tel, `Insert failed (attempt ${tryAgainCount}), retrying...`)
                await new Promise(res => setTimeout(res, 5000)); // صبر ۱ ثانیه‌ای قبل از تلاش بعدی
            }

        } catch (error) {
            tryAgainCount++;
            log.red('TRIP_INSERT', params?.tel, `Exception during insert (attempt ${tryAgainCount}):`, error)
            await new Promise(res => setTimeout(res, 5000));
        }
    }

    if (tryAgainCount === maxRetryCount) {
        log.red('TRIP_INSERT', params?.tel, `************ Failed after ${maxRetryCount} attempts.`);
        if (pCheck?.WIR == 1) {
            error("خطای در ثبت سفر به وجود امده است لطفا با پشتیبان تماس بگیرید")
        }
        try {

            var tripStr = JSON.stringify(trip)
            new sql.Request()
                .input('opCode', sql.Int, trip?.opCode)
                .input('params', sql.NVarChar(sql.MAX), tripStr)
                .execute('Node_Api_Operator_Trip_Insert_Failed')
        } catch (e) {

        }
    }
}


module.exports = {
    insertTrip,
    tripProcessing
}