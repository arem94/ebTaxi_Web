var sql = require('mssql');
const connections = require('../../../config/sqlConnections')
const fs = require('fs');
const path = require('path');
const redisDB = require('../../../config/redis').connect2DB();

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

async function getLastDriverLocation(driverCode) {
    var query = `select lat,lon as lng from  lastLatlon where taxiCod = ${driverCode}`;
    var result = await connections().query(query)
    result = result?.recordset[0]
    return result
}


async function getTripDriverTariffAndUUID(tripCode, driverCode, carCode) {
    //دریافت لیست تعرفه ها
    var query = loadQuery("trip_driver_tariff_find.sql");
    var result = await connections()
        .input('tripCode', sql.Int, tripCode)
        .input('carCode', sql.Int, carCode)
        .input('driverCode', sql.Int, driverCode)
        .query(query)
    result = result?.recordset[0]
    return result
}

async function updateDriverTripTariff2DB(tripUUID, tripCode, driverCode, pricePublish) {
    try {
        //دریافت لیست تعرفه ها
        var query = loadQuery("trip_driver_tariff_update.sql")

        var result = connections()
            .input('tripUUID', sql.NVarChar, tripUUID)
            .input('tripCode', sql.Int, tripCode)
            .input('totalPrice', sql.Int, pricePublish?.totalPrice)
            .input('totalPriceDistance', sql.Int, pricePublish?.totalPriceDistance)
            .input('totalPriceMoving', sql.Int, pricePublish?.totalPriceMoving)
            .input('totalPriceStopping', sql.Int, pricePublish?.totalPriceStopping)
            .input('totalPriceTraffic', sql.Int, pricePublish?.totalPriceTraffic)
            .input('tariffCode', sql.Int, pricePublish?.tariffCode)
            .input('priceDetails', sql.NVarChar, JSON.stringify(pricePublish?.priceDetails))
            .query(query)

        var key = `trip:${tripUUID}`;
        await redisDB.hSet(key, "pricePublish", JSON.stringify(pricePublish))
        await redisDB.hSet(key, "assignedDriver", JSON.stringify(driverCode))
    } catch (e) {
        console.log(e)
    }
}

async function getDriverViolators() {
    try {
        //دریافت لیست تعرفه ها
        var query = loadQuery("driver_violators.sql")

        var result = await connections().query(query)

        console.log(result)
        return result?.recordset
    } catch (e) {
        console.log(e)
    }
}

async function updateDriverTripTariff2DB(tripUUID, tripCode, driverCode, pricePublish) {
    try {
        //دریافت لیست تعرفه ها
        var query = loadQuery("trip_driver_tariff_update.sql")

        var result = connections()
            .input('tripUUID', sql.NVarChar, tripUUID)
            .input('tripCode', sql.Int, tripCode)
            .input('totalPrice', sql.Int, pricePublish?.totalPrice)
            .input('totalPriceDistance', sql.Int, pricePublish?.totalPriceDistance)
            .input('totalPriceMoving', sql.Int, pricePublish?.totalPriceMoving)
            .input('totalPriceStopping', sql.Int, pricePublish?.totalPriceStopping)
            .input('totalPriceTraffic', sql.Int, pricePublish?.totalPriceTraffic)
            .input('tariffCode', sql.Int, pricePublish?.tariffCode)
            .input('priceDetails', sql.NVarChar, JSON.stringify(pricePublish?.priceDetails))
            .query(query)

        var key = `trip:${tripUUID}`;
        await redisDB.hSet(key, "pricePublish", JSON.stringify(pricePublish))
        await redisDB.hSet(key, "assignedDriver", JSON.stringify(driverCode))
    } catch (e) {
        console.log(e)
    }
}


module.exports = {
    getTripDriverTariffAndUUID,
    updateDriverTripTariff2DB,
    getDriverViolators,
    getLastDriverLocation

}