var sql = require('mssql');
const connections = require('../../../config/sqlConnections')
const fs = require('fs');
const path = require('path');
const redisDB = require('./../../../config/redis').connect2DB();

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

async function updateTariff(params) {
    var basicTariffQuery = loadQuery("tariff_update.sql");
    var tariffsResult = await connections()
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
        .input('stepCount', sql.Int, params?.stepCount)
        .input('stepPrice', sql.Int, params?.stepPrice)
        .input('isDefault', sql.Int, params?.isDefault)
        .input('tariffIconUrl', sql.NVarChar, params?.tariffIconUrl)
        .input('tariffDesc', sql.NVarChar, params?.tariffDesc)
        .input('rules', sql.NVarChar, JSON.stringify(params?.rules))
        .query(basicTariffQuery)
    var tariffCode = tariffsResult?.recordset[0].tariffCode

    await redisDB.del('config')
    return tariffCode


}
async function getTariff(fromTime = new Date(), classCode = null, lineCode = null, degree = null, isShowArchive = 0) {
    //دریافت لیست تعرفه ها
    var basicTariffQuery = loadQuery("tariffs.sql");
    var tariffsResult = await connections()
        .input('fromTime', sql.DateTime2, fromTime)
        .input('isShowArchive', sql.Int, isShowArchive)
        .input('classCode', sql.Int, classCode)
        .input('lineCode', sql.Int, lineCode)
        .input('degree', sql.Int, degree)
        .query(basicTariffQuery)
    var tariffs = tariffsResult?.recordset

    //دریافت لیست قوانین هر تعرفه
    tariffs = await Promise.all(
        tariffs?.map(async (item) => {
            var basicTariffRulesQuery = loadQuery("tariff_rules.sql");
            var tariffRulesResult = await connections()
                .input('tariffCode', sql.Int, item?.tariffCode)
                .query(basicTariffRulesQuery)
            var tariffRules = tariffRulesResult?.recordset
            tariffRules = tariffRules.map((rule) => {
                return {
                    ...rule,
                    fromValue: Number(rule.fromValue),
                    toValue: Number(rule.toValue)

                }
            }
            )
            return { ...item, rules: tariffRules };
        })
    );
    return tariffs
}
async function getWeatherConditions() {
    //دریافت شرایط جوی
    var basicWeatherConditions = loadQuery("basic_weatherConditions.sql");
    var weatherConditions = await connections().query(basicWeatherConditions)
    return weatherConditions.recordset
}
async function accessibilities() {
    //دریافت شرایط جوی
    //دریافت ویژگی های سفر
    var basicAccessibilitiesQuery = loadQuery("basic_accessibilities.sql");
    var accessibilities = await connections().query(basicAccessibilitiesQuery)
    return accessibilities.recordset
}
async function accessibilitesInsert(params) {
    //دریافت شرایط جوی
    //دریافت ویژگی های سفر
    var query = loadQuery("basic_accessibilities_insert.sql");
    var result = await connections()
        .input('title', sql.NVarChar, params?.title)
        .input('description', sql.NVarChar, params?.description)
        .input('price', sql.Int, params?.price)
        .input('withoutDestination', sql.Int, params?.withoutDestination)
        .input('stopTimeMin', sql.Int, params?.stopTimeMin)
        .input('fromDistance', sql.Int, params?.fromDistance)
        .input('toDistance', sql.Int, params?.toDistance)
        .input('forceStartTime', sql.Int, params?.forceStartTime)
        .input('forceEndTime', sql.Int, params?.forceEndTime)
        .input('classCode', sql.Int, params?.classCode)
        .input('sortOrder', sql.Int, params?.sortOrder)
        .input('fromPrice', sql.Int, params?.fromPrice)
        .input('showOperator', sql.Int, params?.showOperator)
        .input('showDriver', sql.Int, params?.showDriver)
        .input('toPrice', sql.Int, params?.toPric)
        .query(query)

    return true
}
async function accessibilitesUpdate(params) {
    //دریافت شرایط جوی
    //دریافت ویژگی های سفر
    var query = loadQuery("basic_accessibilities_update.sql");
    var result = await connections()
        .input('id', sql.Int, params?.id)
        .input('title', sql.NVarChar, params?.title)
        .input('description', sql.NVarChar, params?.description)
        .input('price', sql.Int, params?.price)
        .input('withoutDestination', sql.Int, params?.withoutDestination)
        .input('stopTimeMin', sql.Int, params?.stopTimeMin)
        .input('fromDistance', sql.Int, params?.fromDistance)
        .input('toDistance', sql.Int, params?.toDistance)
        .input('forceStartTime', sql.Int, params?.forceStartTime)
        .input('forceEndTime', sql.Int, params?.forceEndTime)
        .input('classCode', sql.Int, params?.classCode)
        .input('sortOrder', sql.Int, params?.sortOrder)
        .input('fromPrice', sql.Int, params?.fromPrice)
        .input('showOperator', sql.Int, params?.showOperator)
        .input('showDriver', sql.Int, params?.showDriver)
        .input('toPrice', sql.Int, params?.toPric)
        .query(query)

    return true
}

async function accessibilitesDelete(params) {
    //دریافت شرایط جوی
    //دریافت ویژگی های سفر
    var query = loadQuery("basic_accessibilities_delete.sql");
    var result = await connections()
        .input('id', sql.Int, params?.accessibilityCode)
        .query(query)

    return true
}

async function cities() {
    //دریافت شرایط جوی
    //دریافت ویژگی های سفر
    var query = loadQuery("cities.sql");
    var cities = await connections().query(query)
    return cities.recordset
}

async function citiesUpdate(params) {
    var query = loadQuery("cities_update.sql");
    var result = await connections()
        .input('cityCode', sql.Int, params?.cityCode)
        .input('cityName', sql.NVarChar, params?.cityName)
        .input('startStation', sql.Int, params?.startStation)
        .input('endStation', sql.Int, params?.endStation)
        .input('limitZoneType', sql.Int, params?.limitZoneType)
        .input('stRegZoneType', sql.Int, params?.stRegZoneType)
        .input('centerLat', sql.Numeric(18,6), params?.centerLat)
        .input('centerLng', sql.Numeric(18,6), params?.centerLng)
        .query(query)
    return result.recordset
}

module.exports = {
    getTariff,
    getWeatherConditions,
    accessibilities,
    accessibilitesUpdate,
    accessibilitesDelete,
    accessibilitesInsert,
    updateTariff,
    cities,
    citiesUpdate
}