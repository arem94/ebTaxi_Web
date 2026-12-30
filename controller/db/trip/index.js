var sql = require('mssql');
const connections = require('../../../config/sqlConnections')

const { default: axios } = require('axios');
const log = require('./../../../helper/log');
const neshan = require('../../geography/neshan');
const redisDB = require('./../../../config/redis').connect2DB();

const fs = require('fs');
const path = require('path');
const { randomUUID } = require('crypto');
const { config } = require('dotenv');
const { duration } = require('moment');
const { error } = require('console');
const { getTariff, getWeatherConditions, accessibilities } = require('../basic');
const { tripProcessing } = require('../tripInsert');
const outputV2 = require('./../../../helper/output-V2');
const { hourMin2Date, toLocalISOString, yyyymmddhhmm, yyyymmdd, hhmmCurrect } = require('./../../../helper/dateHelper');
const { publishEventRedis } = require('@/events/eventPublisher');
const { getLastDriverLocation } = require('../drivers');
const { fa2En } = require('@/helper/numberHelper');

const cache = {};





/**
 * جهت دریافت فایل کوییری sql
 * @param {*} fileName 
 * @returns 
 */
function loadQuery(fileName) {
    if (!cache[fileName]) {
        cache[fileName] = fs.readFileSync(
            path.join(__dirname, './queries', fileName),
            'utf8'
        );
    }
    return cache[fileName];
}
let configPromise = null;

/**
 * دریافت اطلاعات اولیه 
 * @returns 
 */
async function getConfig() {
    var cached = await redisDB.get('config')
    if (cached) {
        return JSON.parse(cached);
    }

    if (!configPromise) {
        configPromise = loadConfigFromDB()
            .then(async config => {
                await redisDB.set(
                    'config',
                    JSON.stringify(config),
                    { EX: 60 }
                );

                return config;
            })
            .finally(() => {
                configPromise = null;
            });
    }

    return configPromise;


}

async function loadConfigFromDB() {
    //دریافت لیست تعرفه ها
    const tariffs = await getTariff()

    //دریافت ویژگی های سفر
    const basicAccessibilities = await accessibilities()
    //دریافت شرایط جوی
    const weatherConditions = await getWeatherConditions()

    return {
        tariffs: tariffs,
        accessibilities: basicAccessibilities,
        weatherConditions: weatherConditions,
        currencyUnit: ' تومان',
        exchangeRate: 0.1
    };
}

/**
 * موقعیت ارسالی را به یک منطقه تطبیق میدهد
 * این پروسه در حال حاضر در sql انجام میشه
 * @param  lat 
 * @param  lng 
 * @returns 
 */
async function findSt(lat, lng) {
    try {
        var query = loadQuery("find_station_code.sql");
        var result = await connections()
            .input('lat', sql.Numeric(18, 6), lat)
            .input('lng', sql.Numeric(18, 6), lng)
            .input('type', sql.Int, 1)
            .input('companyCode', sql.Int, 1)
            .query(query)
        return result?.recordset[0]
    } catch (e) {
        return { stCode: null, lat: null, lng: null }
    }
}




/**
 * جهت دریافت کد مشترک 
 * اطلاعات وارد شده تظبیق داده میشود در صورت عدم وجود افزوده و سپس کد کاربر برگشت میشود
 * @param custTel,
 * @param custMobile,
 * @param custName,
 * @param permanentDesc,
 * @param opCode
 * @returns 
 */
async function addOrUpdateCustomer(params) {
    try {
        const query = loadQuery('customer_update.sql');
        var result = await connections()
            .input('tel', sql.NVarChar, "" + params?.custTel)
            .input('mobile', sql.NVarChar, "" + params?.custMobile)
            .input('custName', sql.NVarChar, "" + params?.custName)
            .input('permanentDesc', sql.NVarChar, "" + params?.permanentDesc ?? '')
            .input('opCode', sql.Int, params?.opCode)
            .query(query)
        return result?.recordset[0]?.custCode;
    } catch (error) {
        console.log(error)
        return null;
    }
}
/**
 * دریافت وضعیت قفل مشترک
 * @param custCode 
 * @returns 
 */
async function getCustLockStatus(custCode) {
    try {
        const query = loadQuery('customer_lock_status.sql');

        var result = await connections()
            .input('custCode', sql.Int, custCode)
            .query(query)

        return result?.recordset[0];
    } catch (error) {
        console.log(error)
        return null;
    }
}

/**
 * روی لیست ادرس ها پیمایش میکند و سپس ایستگاه های هر ادرس را بدست میاورد
 * @param {Address[]} addresses {@link Address}
 */
async function addAddressSt(addresses) {
    addresses = await Promise.all(
        addresses?.map(async (item) => {
            var findST = await findSt(item?.lat, item?.lng)
            return {
                ...item,
                neighbourhoodCode: findST?.stCode,
                neighbourhoodLat: findST?.lat,
                neighbourhoodLng: findST?.lng
            }
        })
    );
    console.log("add address st OK :)")
    return addresses
}

/**
 * @param 
 * @param custName,
 * @param custTel,
 * @param custMobile,
 * @param subscriptionCode,
 * @param opCode,
 * @param permanentDesc,
 * @param voipId,
 * @param desc,
 * @param stopTimeSec,
 * @param gender,
 * @param accessibilities,
 * @param fareExtra,
 * @param fareAlternative,
 * @param fareMinimum,
 * @param agentType,
 * @param {Address[]} addresses {@link Address}
 * @returns 
 */
async function addTrip(trip) {

    const tripUUID = randomUUID().toUpperCase()
    //مرحله اول
    //ایجاد یا به روزرسانی مشترک و دریافت کد مشتری
    var addCustomerParams = {
        custName: trip?.custName,
        custTel: trip?.custTel,
        custMobile: trip?.custMobile,
        subscriptionCode: trip?.subscriptionCode,
        opCode: trip?.opCode,
        permanentDesc: trip?.permanentDesc ?? ''
    }

    if (trip?.addresses?.length < 1) {
        throw new Error('آدرس‌های سفر معتبر نیستند');
    }


    const oSt = await findSt(trip?.addresses[0]?.lat, trip?.addresses[0]?.lng)
    var tariffs = await filterTariff(oSt.stCode, trip?.agentType)
    if (tariffs?.length == 0)
        throw new Error("سرویس دهی در این محدوده امکان پذیر نمیباشد")


    var custCode = await addOrUpdateCustomer(addCustomerParams)
    if (custCode == null) {
        throw new Error('شرمنده! خطای در دریافت کد مشترک وجود دارد');
    }
    tripLog(tripUUID, "Customer added to list : ", custCode)

    //مرحله دوم 
    //بررسی وضعیت مشتری (قفل بودن)
    var custCheck = await getCustLockStatus(custCode)

    if (!custCheck) {
        throw new Error('وضعیت مشترک دریافت نشد');
    }

    if (custCheck.status == 1) {
        tripLog(tripUUID, "Customer check is OK : ", custCode)

        //مرحله سوم
        //پیدا کردن کد ایستگاه های هر آدرس
        var addresses = await addAddressSt(trip?.addresses)

        tripLog(tripUUID, "Find stCode is OK ")

        trip = {
            ...trip,
            tripUUID: randomUUID().toUpperCase(),
            status: 'OK',
            step: 'customerCheck',
            createdAt: Date.now(),
            custCode,
            addresses
        }

        await saveTripRedis(trip)
        return trip
    } else {
        throw new Error(custCheck?.msg);
    }

}

async function calcDistanceAndDuration(addresses) {
    if (addresses?.length > 1) {
        var values = await neshan.directionNearAsync(addresses, true)
        if (values.status) {
            const result = addresses?.map((address, index) => ({
                ...address,
                distanceMeter: index === 0 ? 0 : (values?.legs[index - 1].distance ?? 0),
                durationTimeSec: index === 0 ? 0 : (values?.legs[index - 1].duration ?? 0),
                trafficTimeSec: index === 0 ? 0 : (values?.legs[index - 1].traffic ?? 0),

            }));

            return {
                addresses: result,
                routePath: values?.routePath,
                routeSummary: values?.totalSummary,
                distanceMeter: values?.distance,
                distanceStr: (Math.round(values?.distance / 1000 * 100) / 100).toFixed(2) + ' کیلومتر',

                durationSec: values?.duration,
                durationStr: Math.ceil(values?.duration / 60) + ' دقیقه',

                trafficSec: values?.traffic,
                trafficStr: Math.ceil(values?.traffic / 60) + ' دقیقه',
            };
        }
        else {

            //بعدا باید در صورت خطا از مسیر های افلاین یا مسیر مستقیم استفاده شود
            for (let i = 0; i < addresses.length; i++) {
                if (i > 0) {
                    const current = addresses[i];
                    const next = addresses[i - 1];
                    const distanceMeter = Math.round(calcAirDistance(current?.lat, current?.lng, next?.lat, next?.lng))
                    //1.8 به معنی یک و نیم برابر طول سفر با سرعت 50 کیلو متر در ساعت چقدر میشود
                    //(x*1.5)*3600sec/50000m === x * 0.108
                    const durationSec = Math.round(distanceMeter * 0.108)
                    const trafficSec = Math.round(durationSec * 0.15)

                    var res = {
                        ...addresses[i],
                        distanceMeter: distanceMeter ?? 0,
                        durationTimeSec: durationSec ?? 0,
                        trafficTimeSec: trafficSec ?? 0
                    }
                    addresses[i] = res
                } else {
                    var res = {
                        ...addresses[i],
                        distanceMeter: 0,
                        durationTimeSec: 0,
                        trafficTimeSec: 0
                    }
                    addresses[i] = res
                }
            }

            var totalDistance = addresses.reduce((sum, item) => sum + Number(item.distanceMeter || 0), 0)
            var totalDuration = addresses.reduce((sum, item) => sum + Number(item?.durationTimeSec || 0), 0)
            var totalTraffic = addresses.reduce((sum, item) => sum + Number(item.trafficTimeSec || 0), 0)

            return {
                addresses,
                routePath: null,
                routeSummary: null,
                distanceMeter: totalDistance ?? 0,
                distanceStr: (Math.round((totalDistance ?? 0) / 1000 * 100) / 100).toFixed(2) + ' کیلومتر',
                durationSec: totalDuration ?? 0,
                durationStr: Math.ceil((totalDuration ?? 0) / 60) + ' دقیقه',
                trafficSec: totalTraffic ?? 0,
                trafficStr: Math.ceil((totalTraffic ?? 0) / 60) + ' دقیقه',
            }

        }
    } else {
        const result = addresses?.map((address, index) => ({
            ...address,
            distanceMeter: 0,
            durationTimeSec: 0,
            trafficTimeSec: 0

        }));
        return {
            addresses: result,
            routePath: null,
            routeSummary: null,
            distanceMeter: totalDistance ?? 0,
            distanceStr: (Math.round((totalDistance ?? 0) / 1000 * 100) / 100).toFixed(2) + ' کیلومتر',
            durationSec: totalDuration,
            durationStr: Math.ceil((totalDuration ?? 0) / 60) + ' دقیقه',
            trafficSec: totalTraffic ?? 0,
            trafficStr: Math.ceil((totalTraffic ?? 0) / 60) + ' دقیقه',

        }
    }
}

async function processMetrics(tripUUID) {

    var trip = await getTripRedis(tripUUID)
    var addresses = trip?.addresses

    if (trip?.addresses?.length == 0) {
        throw new Error("خطای در ثبت آدرس ها وجود دارد")
    }
    var ads = await addressCasted(addresses)


    var addressesWithDistance = await calcDistanceAndDuration(ads)


    var stopTimeSec = trip?.stopTimeSec

    // برای سفر های بیشتر 12 دقیقه حداقل ده درصد سفر
    var trafficSec = (addressesWithDistance?.trafficSec ?? 0)
    if ((addressesWithDistance?.durationSec ?? 0) > (12 * 60) && trafficSec < 60) {
        trafficSec = (addressesWithDistance?.durationSec ?? 0) * 0.2
    }

    addresses = revertLatLngToOriginal(addresses, addressesWithDistance?.addresses)
    trip = {
        ...trip,
        durationTimeSec: Math.round((addressesWithDistance?.durationSec ?? 0) * 1.25) ?? 0,
        trafficTimeSec: Math.round(trafficSec * 1.25) ?? 0,
        movingTimeSec: Math.round(((addressesWithDistance.durationSec ?? 0) * 1.25) - (trip?.stopTimeSec ?? 0)) ?? 0,
        stopTimeSec: stopTimeSec,
        routePath: addressesWithDistance?.routePath,
        distanceStr: addressesWithDistance?.distanceStr,
        durationStr: addressesWithDistance?.durationStr,
        trafficStr: addressesWithDistance?.trafficStr,
        distanceMeter: addressesWithDistance?.distanceMeter,
        routeSummary: addressesWithDistance?.routeSummary,
        addresses: addresses,
        status: 'OK',
        step: 'metric'
    }
    await saveTripRedis(trip)
    tripLog(tripUUID, 'trip process metric success :)')
    return trip
}

async function processMandatoryAccessibilities(tripUUID) {


    if (await isTripOK(tripUUID)) {
        var trip = await getTripRedis(tripUUID)
        var config = await getConfig()

        var accessibilities = config.accessibilities?.filter((item) => {
            //افزودن ویژگی های مرتبط با زمان
            var now = new Date()
            var percent = getSecInTimeRange(item?.forceStartTime, item?.forceEndTime, now, trip?.durationTimeSec)
            if (percent)
                return true

            if ((item?.withoutDestination ?? 0) == 0) {
                //افزودن ویژگی های مرتبط با مسافت
                if (
                    ((item?.fromDistance ?? -1) > -1 && trip?.distanceMeter > 0 && item?.fromDistance < trip?.distanceMeter)
                    ||
                    ((item?.toDistance ?? -1) > -1 && trip?.distanceMeter > 0 && item?.toDistance > trip?.distanceMeter)
                ) {
                    return true
                }
                //افزودن ویژگی های مرتبط با مبلغ

                if (
                    ((item?.fromPrice ?? -1) > -1 && item?.fromPrice < trip?.totalPrice)
                    ||
                    ((item?.toPrice ?? -1) > -1 && item?.toPrice > trip?.totalPrice)
                ) {
                    return true
                }
            }


            var aTemp = trip?.accessibilities + ""
            if (aTemp?.split(',').find(v => v == item?.id))
                return true;
            return false
        })

        const ids = accessibilities.map(item => item.id).join(',');
        const titles = accessibilities.map(item => item.title).join(',');

        var trip = {
            ...trip,
            accessibilities: ids,
            accessibilitiesStr: titles,
            status: 'OK',
            step: 'accessibilities_L1'
        }

        await saveTripRedis(trip)
        tripLog(tripUUID, 'trip process mandatory accessibilities success :)')

        return trip
    }
    return undefined;

}

async function findTariff(tariffCode, oStCode, driverCode) {
    const config = await getConfig()

    var vehicle = await drvCode2vehicleType(driverCode)
    const vehicleClass = vehicle?.class ?? -1
    const vehicleDegree = vehicle?.degree ?? -1
    //پیدا کردن تعرفه مجاز سفر
    var tariff = config.tariffs.find(tariff => {

        //در صورتی که کد تعرفه ارسال شده باشد همان تعرفه برگشت داده میشود
        if (tariff.tariffCode == tariffCode)
            return true

        if (tariffCode > 0)
            return false


        var status = true;
        // بازه ایستگاه تعریف شده باشد
        if (!((tariff.fromSt ?? -1) == -1 && (tariff.toSt ?? -1) == -1))
            //در بازه ایستگاه تعرفه نباشد
            if (!(oStCode >= tariff.fromSt && oStCode <= tariff.toSt)) {
                status = false;
            }

        // کلاس تعرفه تعریف شده باشد
        // یا
        // کلاس تعرفه از ورودی دریافت شده باشد
        if ((tariff?.classCode ?? - 1) > -1 && (vehicleClass ?? -1) > -1)
            //کلاس تعرفه مشابه نباشد
            if (vehicleClass != tariff.classCode) {
                status = false;
            }

        // درجه تعرفه تعریف شده باشد
        // یا
        // درجه تعرفه از ورودی دریافت شده باشد
        if ((tariff?.degree ?? - 1) > -1 && (vehicleDegree ?? -1) > -1)
            //درجه تعرفه مشابه نباشد
            if (vehicleDegree != tariff.degree) {
                status = false;
            }

        // در غیر اینصورت تعریف مطابقت دارد و باید برگشت شود
        return status;

    })
    return tariff
}

const KEY_PHONE = 1
const KEY_APP = 2
const KEY_TAXI_METER = 3

/**
 * 
 * @param oStCode 
 * @param agentType {@link  KEY_PHONE} ,{@link  KEY_APP} ,{@link  KEY_TAXI_METER}
 * @returns 
 */
async function filterTariff(oStCode, agentType) {
    const config = await getConfig()

    //پیدا کردن تعرفه مجاز سفر
    var tariffs = config.tariffs.filter(tariff => {

        var status = false
        if (tariff.useInCustomer == 1 && agentType == KEY_APP) {
            status = true
        }
        if (tariff.useInOperator == 1 && agentType == KEY_PHONE) {
            status = true
        }
        if (tariff.useInTaximeter == 1 && agentType == KEY_TAXI_METER) {
            status = true
        }

        if (status) {
            // بازه ایستگاه تعریف شده باشد
            if (!((tariff.fromSt ?? -1) == -1 && (tariff.toSt ?? -1) == -1))
                //در بازه ایستگاه تعرفه نباشد
                if (!(oStCode >= tariff.fromSt && oStCode <= tariff.toSt)) {
                    return false;
                }

            // در غیر اینصورت تعریف مطابقت دارد و باید برگشت شود
            return true;
        }
        return false
    })
    return tariffs
}

/**
 * 
 * @param {*} distanceMeter 
 * @param {*} movingTimeSec 
 * @param {*} stopTimeSec 
 * @param {*} trafficTimeSec 
 * @param {*} tariff 
 * @returns 
 */
async function applyTariffBasePrice(trip, tariff) {

    //پیدا کردن بازه ها
    var distanceRules = tariff?.rules.filter(item => (item?.conditionCode == 1))
    var distanceRanges = findRanges(distanceRules, trip?.distanceMeter / 1000.00) // unit meter

    var movingTimeRules = tariff?.rules.filter(item => (item?.conditionCode == 2))
    var movingTimeRanges = findRanges(movingTimeRules, trip?.movingTimeSec / 60.0) // unit minute

    var stoppingTimeRules = tariff?.rules.filter(item => (item?.conditionCode == 3))
    var stoppingTimeRanges = findRanges(stoppingTimeRules, trip?.stopTimeSec / 60.0)

    var trafficTimeRules = tariff?.rules.filter(item => (item?.conditionCode == 4))
    var trafficTimeRanges = findRanges(trafficTimeRules, trip?.trafficTimeSec / 60.0)

    // محاسبه اولیه
    var priceDetails = []
    priceDetails.push({
        rangePrice: tariff.incomePrice,
        pricePerUnit: tariff.incomePrice,
        conditionCode: 0,
        priceType: 0,
        ruleId: 0,
        startValue: 1,
        endValue: 1,
        desc: "مبلغ ورودی"
    })

    distanceRanges.map((range, index) => {
        var rangePrice = calcPriceUnit(range?.from, range?.to, tariff.pricePerKM)
        priceDetails.push({
            rangePrice,
            pricePerUnit: tariff.pricePerKM,
            conditionCode: 1,
            ruleId: 0,
            priceType: 0,
            startValue: range?.from,
            endValue: range?.to,
            desc: "محاسبه ابتدایی مسافت"
        })
    })

    movingTimeRanges.map((range, index) => {
        var rangePrice = calcPriceUnit(range?.from, range?.to, tariff.pricePerMovingMin)
        priceDetails.push({
            rangePrice,
            pricePerUnit: tariff.pricePerMovingMin,
            conditionCode: 2,
            ruleId: 0,
            priceType: 0,
            startValue: range?.from,
            endValue: range?.to,
            desc: "محاسبه ابتدایی زمان حرکت"
        })
    })

    stoppingTimeRanges.map((range, index) => {
        var rangePrice = calcPriceUnit(range?.from, range?.to, tariff.pricePerStoppingMin)
        priceDetails.push({
            rangePrice,
            pricePerUnit: tariff.pricePerStoppingMin,
            conditionCode: 3,
            ruleId: 0,
            priceType: 0,
            startValue: range?.from,
            endValue: range?.to,
            desc: "محاسبه ابتدایی توقف"

        })
    })

    trafficTimeRanges.map((range, index) => {
        var rangePrice = calcPriceUnit(range?.from, range?.to, tariff.pricePerTrafficMin)
        priceDetails.push({
            rangePrice,
            pricePerUnit: tariff.pricePerTrafficMin,
            conditionCode: 4,
            ruleId: 0,
            priceType: 0,
            startValue: range?.from,
            endValue: range?.to,
            desc: "محاسبه ابتدایی ترافیک"

        })
    })

    return priceDetails
}

/**
 * 
 * @param {*} addresses 
 * @param {*} distanceMeter 
 * @param {*} movingTimeSec 
 * @param {*} stopTimeSec 
 * @param {*} trafficTimeSec 
 * @param {*} createdAt 
 * @param {*} durationTimeSec 
 * @param {*} tariff 
 * @returns 
 */
async function applyTariffRules(trip, tariff, priceDetails) {
    var lastDestStCode = trip?.addresses[trip?.addresses?.length - 1]?.neighbourhoodCode

    //محاسبه شرط ها
    tariff.rules?.map((rule, index) => {
        //بدست اوردن مقدار قابل محاسبه در شروط
        var metricValue
        var metricIsHour = false
        var metricLength
        switch (rule?.conditionCode) {
            case 1:
                metricValue = trip?.distanceMeter / 1000.00
                break
            case 2:
                metricValue = trip?.movingTimeSec / 60.0
                break
            case 3:
                metricValue = trip?.stopTimeSec / 60.0
                break
            case 4:
                metricValue = trip?.trafficTimeSec / 60.0
                break
            case 5:
                metricValue = lastDestStCode
                break
            case 6:
                metricIsHour = true
                metricValue = trip?.createdAt
                metricLength = trip?.durationTimeSec
                break
            case 7:
                metricValue = trip?.addresses?.length
                break
        }


        var totalPrice = priceDetails.reduce((sum, item) => sum + Number(item.rangePrice || 0), 0);
        var rulePrice = rule?.price

        //محاسبه شروط بر اساس نوع
        switch (rule?.priceType) {
            case 1:
                //محاسبه قیمت از ابتدا

                if (isInRange(rule?.fromValue, rule?.toValue, metricValue, metricIsHour, metricLength)) {
                    priceDetails = priceDetails.filter(PD => {
                        if (PD?.conditionCode == rule.conditionCode)
                            return false
                        else
                            return true
                    })

                    var rangePrice = calcPriceUnit(0, metricValue, rule?.price)
                    priceDetails.push({
                        rangePrice,
                        pricePerUnit: rulePrice,
                        conditionCode: rule?.conditionCode,
                        ruleId: rule?.trId,
                        priceType: 1,
                        startValue: 0,
                        endValue: metricValue,
                        desc: "تغییر قیمت از ابتدای محاسبات "
                    })
                }
                break
            case 2:
                //محاسبه قیمت فقط در بازه
                var toValue = rule?.toValue ?? metricValue
                if (rule?.toValue > metricValue)
                    toValue = metricValue

                var fromValue = rule?.fromValue ?? 0

                priceDetails = priceDetails.map((PD, index) => {
                    if (PD?.startValue >= fromValue && PD?.endValue <= toValue && PD.conditionCode == rule?.conditionCode) {
                        var rangePrice = calcPriceUnit(fromValue, toValue, rule?.price)
                        return {
                            rangePrice,
                            pricePerUnit: rulePrice,
                            conditionCode: rule?.conditionCode,
                            ruleId: rule?.trId,
                            priceType: 2,
                            startValue: fromValue,
                            endValue: toValue,
                            desc: "تغییر قیمت فقط در بازه "

                        }
                    } else {
                        return PD
                    }
                })

                break
            case 3:
                //محاسبه قیمت ثابت جایگزین
                if (isInRange(rule?.fromValue, rule?.toValue, metricValue, metricIsHour, metricLength)) {
                    priceDetails.length = 0
                    priceDetails.push({
                        rangePrice: rulePrice,
                        pricePerUnit: rulePrice,
                        conditionCode: rule?.conditionCode,
                        ruleId: rule?.trId,
                        priceType: 3,
                        startValue: rule?.fromValue,
                        endValue: rule?.toValue,
                        desc: "قیمت ثابت جایگزین"

                    })
                }

                break
            case 4:
                //محاسبه افزایش یا کاهش قیمت
                if (isInRange(rule?.fromValue, rule?.toValue, metricValue, metricIsHour, metricLength)) {
                    var desc = ''
                    var unit = 'ریال'
                    if (rulePrice < 200 && rulePrice > -200) {
                        if (metricIsHour) {
                            var secInTimeRange = getSecInTimeRange(rule?.fromValue, rule?.toValue, metricValue, metricLength)
                            var percentInRange = secInTimeRange * 100 / metricLength
                            var partPriceOnRange = (totalPrice / 100 * Math.abs(percentInRange))
                            rulePrice = (partPriceOnRange / 100 * Math.abs(rulePrice)) * Math.sign(rulePrice)

                            desc = "اعمال بروی " + Math.round(percentInRange) + ' درصد مبلغ سفر'
                        } else {
                            rulePrice = (totalPrice / 100 * Math.abs(rulePrice)) * Math.sign(rulePrice)
                        }
                        unit = " درصد"
                    }

                    priceDetails.push({
                        rangePrice: rulePrice,
                        pricePerUnit: rule?.price,
                        conditionCode: rule?.conditionCode,
                        ruleId: rule?.trId,
                        priceType: 4,
                        startValue: rule?.fromValue,
                        endValue: rule?.toValue,
                        desc: (Math.sign(rulePrice) > 0 ? "افزایش" : "کاهش") + " " + rule?.price + " " + unit + " " + desc
                    })
                }
                break
            case 5:
                if (isInRange(rule?.fromValue, rule?.toValue, metricValue, metricIsHour, metricLength)) {

                    if (rulePrice > totalPrice) {
                        priceDetails.length = 0
                        priceDetails.push({
                            rangePrice: rulePrice,
                            pricePerUnit: rulePrice,
                            conditionCode: rule?.conditionCode,
                            ruleId: rule?.trId,
                            priceType: 5,
                            startValue: rule?.fromValue,
                            endValue: rule?.toValue,
                            desc: "افزایش کرایه به حداقل قیمت"
                        })
                    }
                }
                break
            case 6:
                //محاسبه افزایش یا کاهش قیمت به ازای هر واحد
                if (isInRange(rule?.fromValue, rule?.toValue, metricValue, metricIsHour, metricLength)) {
                    var desc = ''
                    var unit = 'ریال'
                    if (rulePrice < 200 && rulePrice > -200) {
                        if (metricIsHour) {
                            var secInTimeRange = getSecInTimeRange(rule?.fromValue, rule?.toValue, metricValue, metricLength)
                            var percentInRange = secInTimeRange * 100 / metricLength
                            var partPriceOnRange = (totalPrice / 100 * Math.abs(percentInRange))
                            rulePrice = (partPriceOnRange / 100 * Math.abs(rulePrice)) * Math.sign(rulePrice)

                            desc = "اعمال بروی " + Math.round(percentInRange) + ' درصد مبلغ سفر'
                        } else {
                            rulePrice = (totalPrice / 100 * Math.abs(rulePrice)) * Math.sign(rulePrice)
                        }
                        unit = " درصد"
                    }

                    rulePrice = rulePrice * (metricValue - rule?.fromValue)
                    priceDetails.push({
                        rangePrice: rulePrice,
                        pricePerUnit: rule?.price,
                        conditionCode: rule?.conditionCode,
                        ruleId: rule?.trId,
                        priceType: 6,
                        startValue: rule?.fromValue,
                        endValue: rule?.toValue,
                        desc: (Math.sign(rulePrice) > 0 ? "افزایش" : "کاهش") + " به ازای " + (metricValue - rule?.fromValue) + ' واحد ' + rule?.price + " " + unit + " " + desc
                    })
                }
                break
        }

    })

    return priceDetails

}
/**
 * @param {*} fareExtra 
 * @returns 
 */
async function applyTariffOperatorExtra(trip, priceDetails) {
    //بدست اوردن جمع کل مبلغ سفر
    var totalPriceFinal = priceDetails.reduce((sum, item) => sum + Number(item.rangePrice || 0), 0)

    // افزایش یا کاهش قیمت اپراتور
    if (trip?.fareExtra != 0 && trip?.fareExtra != null) {
        var rangePrice = trip?.fareExtra
        if (rangePrice < 200 && rangePrice > -200) {
            rangePrice = (totalPriceFinal / 100 * Math.abs(rangePrice)) * Math.sign(rangePrice)
        }
        priceDetails.push({
            rangePrice: rangePrice,
            pricePerUnit: trip?.fareExtra,
            conditionCode: 0,
            ruleId: 0,
            priceType: 4,
            startValue: 0,
            endValue: 0,
            desc: "افزایش یا کاهش توسط اپراتور"
        })
    }

    return priceDetails


}
/**
 * @param {*} addresses 
 * @returns 
 */
async function applyTariffWeather(trip, config, priceDetails) {
    var oStCode = trip?.addresses[0]?.neighbourhoodCode

    var totalPriceFinal = priceDetails.reduce((sum, item) => sum + Number(item.rangePrice || 0), 0)

    // محاسبه درصد شرایط جوی
    config?.weatherConditions?.map(wc => {
        if (wc.fromStCode <= oStCode && wc.toStCode >= oStCode) {
            var extraPrice = totalPriceFinal / 100 * Math.abs(wc?.percent) * Math.sign(wc?.percent)
            priceDetails.push({
                rangePrice: extraPrice,
                pricePerUnit: wc?.percent,
                conditionCode: 0,
                ruleId: 0,
                priceType: 4,
                startValue: 0,
                endValue: 0,
                desc: "افزایش یا کاهش شرایط جوی : " + wc.desc
            })
        }
    })
    return priceDetails

}

/**
 * 
 * @param {*} fareAlternative 
 * @returns 
 */
async function applyTariffAlternativeFare(trip, priceDetails) {

    var totalPriceFinal = priceDetails.reduce((sum, item) => sum + Number(item.rangePrice || 0), 0)

    // قیمت ثابت اپراتور
    if (trip?.fareAlternative > 0) {
        priceDetails.length = 0
        totalPriceFinal = trip?.fareAlternative
        priceDetails.push({
            rangePrice: trip?.fareAlternative,
            pricePerUnit: trip?.fareAlternative,
            conditionCode: 8,
            ruleId: 0,
            priceType: 3,
            startValue: 0,
            endValue: 0,
            desc: "قیمت ثابت جایگزین اپراتور "

        })
    }
    return priceDetails


}
/**
 * 
 * @param {*} fareMinimum 
 * @param {*} priceDetails 
 * @returns 
 */
async function applyTariffMinimumFare(trip, priceDetails) {

    var totalPriceFinal = priceDetails.reduce((sum, item) => sum + Number(item.rangePrice || 0), 0)

    if (totalPriceFinal < trip?.fareMinimum) {

        priceDetails.length = 0
        totalPriceFinal = trip?.fareMinimum
        priceDetails.push({
            rangePrice: trip?.fareMinimum,
            pricePerUnit: trip?.fareMinimum,
            conditionCode: 8,
            ruleId: 0,
            priceType: 3,
            startValue: 0,
            endValue: 0,
            desc: "حداقل قیمت ثابت جایگزین اپراتور "

        })
    }
    return priceDetails


}

/**
 * 
 * @param {*} accessibilities 
 * @returns 
 */
async function applyTariffAccessibility(trip, config, priceDetails) {
    var totalPriceFinal = priceDetails.reduce((sum, item) => sum + Number(item.rangePrice || 0), 0)

    // محاسبه قیمت ویژگی های سفر
    config.accessibilities?.map(accessibility => {
        var aTemp = trip?.accessibilities + ""
        if (aTemp?.split(',').find(v => v == accessibility?.id)) {
            var rangePrice = accessibility?.price ?? 0
            if (rangePrice > 0) {
                if (rangePrice < 200 && rangePrice > -200) {
                    rangePrice = (totalPriceFinal / 100 * Math.abs(rangePrice)) * Math.sign(rangePrice)
                }
                priceDetails.push({
                    rangePrice: rangePrice,
                    pricePerUnit: accessibility?.price,
                    conditionCode: 0,
                    ruleId: 0,
                    priceType: 4,
                    startValue: 0,
                    endValue: 0,
                    desc: "افزایش یا کاهش ویژگی سفر : " + accessibility.title
                })
            } else if (rangePrice == -1) {
                priceDetails.length = 0
            }
        }
    })
    return priceDetails

}

async function processPrice(trip, tariff) {
    var config = await getConfig()

    if (!tariff) {
        throw new Error("محاسبه قیمت امکان پذیر نمیباشد")
    }


    var priceDetails = await applyTariffBasePrice(trip, tariff)
    priceDetails = await applyTariffRules(trip, tariff, priceDetails)
    priceDetails = await applyTariffOperatorExtra(trip, priceDetails);
    priceDetails = await applyTariffWeather(trip, config, priceDetails);
    priceDetails = await applyTariffAccessibility(trip, config, priceDetails);
    priceDetails = await applyTariffAlternativeFare(trip, priceDetails);
    priceDetails = await applyTariffMinimumFare(trip, priceDetails);

    //رند کردن مبلغ 
    var totalPriceFinal = priceDetails.reduce((sum, item) => sum + Number(item.rangePrice || 0), 0)
    var totalPriceDistance = priceDetails.filter(item => item.conditionCode === 1).reduce((sum, item) => sum + Number(item.rangePrice || 0), 0)
    var totalPriceMoving = priceDetails.filter(item => item.conditionCode === 2).reduce((sum, item) => sum + Number(item.rangePrice || 0), 0)
    var totalPriceStopping = priceDetails.filter(item => item.conditionCode === 3).reduce((sum, item) => sum + Number(item.rangePrice || 0), 0)
    var totalPriceTraffic = priceDetails.filter(item => item.conditionCode === 4).reduce((sum, item) => sum + Number(item.rangePrice || 0), 0)

    var roundCount = Math.pow(10, tariff?.roundNumber)
    totalPriceFinal = Math.round(totalPriceFinal / roundCount * config?.exchangeRate) * (roundCount / config?.exchangeRate)
    var priceStr = formatNumberWithCommas((totalPriceFinal * config?.exchangeRate)) + config?.currencyUnit

    if (totalPriceFinal == 0) {
        priceStr = 'پس کرایه'
    }

    var price = {
        tariffName: tariff?.tariffName ?? '',
        tariffDesc: tariff?.tariffDesc ?? '',
        tariffIconUrl: tariff?.tariffIconUrl ?? '',
        tariffCode: tariff?.tariffCode ?? 0,
        priceDetails,
        totalPrice: totalPriceFinal,
        priceDesc: "",
        priceStr: priceStr,
        totalPriceDistance,
        currencyUnit: config?.currencyUnit,
        exchangeRate: config?.exchangeRate,
        roundNumber: roundCount,
        totalPriceMoving,
        totalPriceStopping,
        totalPriceTraffic,
        stepCount: tariff.stepCount,
        stepPrice: tariff.stepPrice,
    }
    if (priceDetails.length == 0) {
        price = {
            ...price,
            payablePrice: 0,
            totalPrice: 0,
            priceDesc: price.priceDesc,
            priceStr: "پس کرایه"
        }
    }

    tripLog(trip?.tripUUID, 'trip process price for tariff code ', tariff.tariffCode, ' success :)')
    return price
}

function formatNumberWithCommas(number) {
    return number.toLocaleString('en-US');
}

function timestampToDecimalHour(timestamp = Date.now()) {
    const date = new Date(timestamp);
    return date.getHours() + date.getMinutes() / 60 + date.getSeconds() / 3600;
}

function calcPriceUnit(fromValue, toValue, pricePerUnit) {
    return (toValue - fromValue) * pricePerUnit;
}

function findRanges(list, maxValue) {

    const values = [
        0,
        maxValue,
        ...list.flatMap(item => [
            Number(item.fromValue),
            Number(item.toValue)
        ])
    ];

    const sortedValues = [
        ...new Set(
            values
                .filter(v => v != null)
                .filter(v => v >= 0 && v <= maxValue)
        )
    ].sort((a, b) => a - b);

    const ranges = [];

    for (let i = 0; i < sortedValues.length - 1; i++) {
        ranges.push({
            from: sortedValues[i],
            to: sortedValues[i + 1]
        });
    }

    return ranges;
}

function isInRange(from, to, value, isHour, duration) {
    if (isHour) {
        var secInTimeRange = getSecInTimeRange(from, to, value, duration)
        return secInTimeRange > 0
    } else {

        return (
            (from == null || from === -1 || value >= from) &&
            (to == null || to === -1 || value <= to)
        );
    }
}

async function processTrip(tripUUID) {
    //محاسبه مدت و مسافت سفر
    var trip = await processMetrics(tripUUID)

    // محاسبه کرایه
    {
        trip = await getTripRedis(tripUUID)

        //درصورت عدم ارسال نوع سفر تمامی انواع سفر های موجود برگشت داده میشود
        var availableTariffs = []

        var oStCode = trip?.addresses[0]?.neighbourhoodCode
        if ((trip?.tariffCode ?? -1) < 0) {
            var tariffs = await filterTariff(oStCode, trip?.agentType)
            var availableTariffs = await Promise.all(
                tariffs?.map(async (tariff) => {
                    return await processPrice(trip, tariff)
                })
            );
            availableTariffs = availableTariffs.filter(x => x != null);
        } else {
            var tariff = await findTariff(trip?.tariffCode)
            availableTariffs.push(await processPrice(trip, tariff))
        }
    }
    trip = {
        ...trip,
        availableTariffs,
        status: 'OK',
        step: 'pricing'
    }
    await saveTripRedis(trip)


    // افزودن ویژگی های اجباری
    await processMandatoryAccessibilities(tripUUID)
    trip = await getTripRedis(tripUUID)
    return trip
}


async function cancelTripDB(tripCode) {
    var query = loadQuery("trip_cancel.sql")

    var result = connections()
        .input('tripCode', sql.Int, tripCode)
        .query(query)

}

async function cancelTrip(tripUUID) {
    const trip = await getTripRedis(tripUUID)
    var key = `trip:${tripUUID}`;
    await redisDB.expire(key, 60 * 3);
    await redisDB.hDel(key, "tripCode")
    cancelTripDB(trip?.tripCode)
}

async function saveTripRedis(trip) {
    const hashData = {};
    for (const [key, value] of Object.entries(trip)) {
        hashData[key] =
            typeof value === "object"
                ? JSON.stringify(value)
                : String(value);
    }

    //ذخیره در Redis
    var key = `trip:${trip.tripUUID}`;
    await redisDB.hSet(key, hashData);

    await redisDB.expire(key, 300);
}

async function getTripRedis(tripUUID) {
    var isExist = await redisDB.exists(`trip:${tripUUID}`)


    if (isExist == 0) {
        return await loadFromMSSQL2Redis(null, tripUUID);
    }

    var data = await redisDB.hGetAll(`trip:${tripUUID}`)

    for (const [key, value] of Object.entries(data)) {
        if (key === 'voipId') {
            data[key] = value;
            continue;
        }
        try {
            data[key] = JSON.parse(value);
        } catch {
            // مقدار string معمولی است
        }
    }

    return data
}

async function isTripOK(tripUUID) {
    var status = await redisDB.hGet(`trip:${tripUUID}`, 'status')
    if (status == 'OK') {
        return true;
    } else {
        return false;
    }
}

/**
 * این تابع تست و نتیجه کاملا درست میباشد
 * @param {*} startHour عدد صحیح بین 0 تا 24
 * @param {*} endHour  عدد صحیح بین 0 تا 24
 * @param {*} startCalc  تایم استمپ به میلی ثانیه UTC
 * @param {*} durationSec  مدت به ثانیه
 * @returns نتیجه ثانیه های است که در بازه مربوطه قرار میگیرد
 */
function getSecInTimeRange(startHour, endHour, startCalc, durationSec) {

    var startTripTime = new Date(startCalc)
    var endTripTime = new Date(startTripTime.getTime() + durationSec * 1000)

    var today = new Date(startCalc)
    var yesterday = new Date(today.getTime() - 86400000)
    var tommaro = new Date(today.getTime() + 86400000)

    var currentHour = today.getHours()
    var startTime = today.setHours(startHour, 0, 0)
    var endTime = today.setHours(endHour, 0, 0)

    if (startHour > endHour) {
        startTime = today.setHours(startHour, 0, 0)
        endTime = tommaro.setHours(endHour, 0, 0)
        if (endHour > currentHour) {
            startTime = yesterday.setHours(startHour, 0, 0)
            endTime = today.setHours(endHour, 0, 0)
        }
    }

    startTripTime = startTripTime.getTime()
    endTripTime = endTripTime.getTime()

    var inTimeDuration = 0
    var outTimeDuration = durationSec * 1000

    var fromSTrip2STime = (startTripTime - startTime) * -1
    var fromETrip2STime = (endTripTime - startTime) * -1
    var fromSTrip2ETime = (startTripTime - endTime) * -1
    var fromETrip2ETime = (endTripTime - endTime) * -1

    if (fromSTrip2STime > 0 && fromETrip2STime < 0 && fromSTrip2ETime > 0 && fromETrip2ETime > 0) {
        outTimeDuration = startTripTime - startTime
        inTimeDuration = startTime - endTripTime
    } else if (fromSTrip2STime < 0 && fromETrip2STime < 0 && fromSTrip2ETime > 0 && fromETrip2ETime > 0) {
        inTimeDuration = durationSec * 1000
        outTimeDuration = 0
    } else if (fromSTrip2STime < 0 && fromETrip2STime < 0 && fromSTrip2ETime > 0 && fromETrip2ETime < 0) {
        inTimeDuration = startTripTime - endTime
        outTimeDuration = endTime - endTripTime
    }

    return Math.abs(inTimeDuration / 1000)
}

/**
 * 
 * @param {string} custName, --نام مشتری
 * @param {string} custTel,  -- شماره تماس
 * @param {string} custMobile, --شماره همراه مشتری
 * @param {int} subscriptionCode, --کد اشتراک
 * @param {int} opCode, -- کد اپراتور
 * 
 * @param {string} permanentDesc, --توضیحات دائمی
 * @param {string} voipId, --کد صدای تماس
 * @param {string} desc, -- توضیحات
 * @param {int} stopTimeSec, --زمان توقف به ثانیه
 * @param {int} gender, -- جنسیت (0 خانم) (1 آقا) (-1 نامشخص)
 * 
 * @param {string} accessibilities, ویژگی های سفر یک رشته به هم پیوسته با "," 
 * @param {number} fareExtra, -- مبلغ اضافه
 * @param {number} fareAlternative, مبلغ جایگزین
 * @param {number} fareMinimum, -- حداقل مبلغ
 * @param {int} agentType, -- درخواست دهنده (موبایل، اپ، ویندوز، ...)
 * 
 * @param {Address[]} addresses {@link Address} 
 * @param {*} callback 
 * @returns 
 */
async function addAndProcessTrip(params, callback) {


    var addTripRes = await addTrip(params)
    callback(1, addTripRes)
    var availableTripRes = await processTrip(addTripRes?.tripUUID)
    if (availableTripRes?.availableTariffs?.length == 0) {
        throw new Error("نرخ دهی برای این مشخصات تعریف نشده است")
    }


    var trip = await getTripRedis(availableTripRes?.tripUUID)

    // trip?.availableTariffs?.forEach(item => {
    //     delete item.priceDetails;
    // });

    var warningMessage = ""
    if (!trip?.voipId) {
        warningMessage = "هشدار : فرم بدون صدای مشتری میباشد"
    }

    const exists = await redisDB.exists(`tripUserMobile:${trip?.custMobile}`);

    if (exists) {
        // در ۱۰ دقیقه اخیر ثبت شده
        warningMessage = 'هشدار : فرم تکراری است و لحظاتی قبل ثبت شده است. , در صورت ثبت اشتباه مشمول جریمه میشوید'
    }


    var result = {
        tripUUID: trip?.tripUUID,
        availableTariffs: trip?.availableTariffs,
        distanceStr: trip?.distanceStr,
        durationStr: trip?.durationStr,
        trafficStr: trip?.trafficStr,
        routePath: trip?.routePath ?? '',
        routeSummary: trip?.routeSummary,
        warningMessage
    }
    callback(3, result)
    return trip
}

async function publishTrip(tripUUID, tariffCode, targetDriverCode, publishDesc, reserveTime, isInPerson) {
    var trip = await getTripRedis(tripUUID)

    if (!trip) {
        throw new Error("این سفر منقضی شده است")
    }

    var key = `trip:${tripUUID}`;
    var tripCode = await redisDB.hGet(key, "tripCode", tripCode ?? 0)

    if (tripCode > 0) {
        throw new Error("این سفر تکراری میباشد و قبلا ثبت شده است")
    }

    var pricePublish = trip?.availableTariffs?.find(item => (item?.tariffCode == tariffCode))
    await redisDB.hSet(key, "desc", trip.desc + " " + publishDesc)
    await redisDB.hSet(key, "pricePublish", JSON.stringify(pricePublish))
    await redisDB.hSet(key, "targetDriverCode", targetDriverCode ?? 0)
    if (reserveTime) {
        var reserverDesc = 'رزرو برای : ' + toLocalISOString(reserveTime)

        reserverDesc = fa2En(reserverDesc)
        await redisDB.hSet(key, "reserveTime", reserveTime.getTime())
        await redisDB.hSet(key, "desc", reserverDesc)
    }


    await redisDB.set(`tripUserMobile:${trip?.custMobile}`, '1', {
        EX: 600
    });
    await redisDB.expire(key, 24 * 60 * 60);

    tripLog(tripUUID, "publish trip redis success")
    trip = await getTripRedis(tripUUID)
    var tripCode = await saveTrip2MSSQL(trip, isInPerson)
    await redisDB.hSet(key, "tripCode", tripCode ?? 0)
    redisDB.set(`tripCode:${tripCode}`, tripUUID)

    trip = await getTripRedis(tripUUID)
    publishEventRedis("NEW_TRIP_RELEASE", trip)

    tripLog(tripUUID, "publish trip success :)")
    return await getTripRedis(tripUUID)
}



/**
 * @typedef {Object} Address
 * @property {string} fullAddress - متن آدرس
 * @property {string} findAddress - متن آدرس
 * @property {string} cityCode - متن آدرس
 * @property {string} cityName - متن آدرس
 * @property {number} lat - عرض جغرافیایی
 * @property {number} lng - طول جغرافیایی
 */



/**
 * @param tripCode
 * @param {Address[]} addresses {@link Address}
 * @param accessibilities یک رشته متنی از Id ها با کاما از هم تفکیک شدن
 * @param accessibilityStr 
 * @param stopTime به دقیقه
 * @param custName 
 * @param custMobile
 * @param fareAlternative
 * @param fareExtra
 * @param desc توضیحت
 * @param permanentDesc توضیحات دائمی
 * @param opCode 
 */
async function editTripHandler(req, res) {
    var trip = await findTripByOldCode(req.body?.tripCode)

    try {
        var result = await editTripOnRedis(trip?.tripUUID, req.body?.addresses, (req.body?.stopTime * 60), req.body?.accessibilities, req.body)
        outputV2.response(req, res, { status: 1, msg: 'سفر با موفقیت ویرایش شد' })
    } catch (err) {
        console.log(err)
        outputV2.error(req, res, err.message, err)
    }
}


async function editTripOnRedis(tripUUID, addresses, stopTimeSec, accessibilities, params) {

    var trip = await getTripRedis(tripUUID)

    if (!trip) {
        throw new Error("چنین سفری وجود ندارد")
    }

    const key = `trip:${tripUUID}`

    var compareResult = compareAddressLocations(trip?.addresses, addresses)
    var isChanged = false;
    var addressChanges = []

    //در صورتی که آدرس های مشترک تغییری نداشته باشد به محاسبات مسافت و مسیر دست زده نمیشود 
    //در غیر این صورت محاسبه مسافت مجدد انجام میگیرد
    if (!compareResult.isSame) {
        tripLog(tripUUID, "addresses have been change and recalc mertic values ")
        addresses = await addAddressSt(addresses)
        await redisDB.hSet(key, "addresses", JSON.stringify(addresses))
        await processMetrics(tripUUID)
        //لیست آدرس های تغییر یافته اماده برای ارسال در mssql
        addressChanges = compareResult?.changes?.filter(item => item.type == 'CHANGED')

        addressChanges = addressChanges.map(item => {
            return {
                lat: item?.old?.lat,
                lng: item?.old?.lng,
                fullAddress: item?.old?.fullAddress
            }
        })

        isChanged = true
    }

    //بررسی تغییر در مقدار توقف
    if (trip?.stopTimeSec != stopTimeSec) {
        await redisDB.hSet(key, "stopTimeSec", stopTimeSec ?? 0)
        isChanged = true
    }

    //بررسی تغییر در مقدار ویژگیهای سفر
    //در صورت تغییر ویژگی ها مجدد بررسی میشود
    if (trip?.accessibilities != accessibilities) {
        await redisDB.hSet(key, "accessibilities", accessibilities ?? '')
        await processMandatoryAccessibilities(tripUUID)
        isChanged = true
    }

    if (trip?.fareAlternative != (params?.fareAlternative ?? 0) || trip?.fareExtra != (params?.fareExtra ?? 0)) {
        await redisDB.hSet(key, "fareAlternative", (params?.fareAlternative ?? 0))
        await redisDB.hSet(key, "fareExtra", (params?.fareExtra ?? 0))
        isChanged = true
    }

    await redisDB.hSet(key, "custName", params?.custName ?? '')
    await redisDB.hSet(key, "custMobile", params?.custMobile ?? '')
    await redisDB.hSet(key, "desc", params?.dynamicDesc ?? '')
    await redisDB.hSet(key, "permanentDesc", params?.desc ?? '')

    //در صورتی که تغییری در سفر رخ داده باشد محاسبات قیمت مجدد انجام میشود
    if (isChanged) {
        trip = await reProcessPrice4Driver(tripUUID, trip?.assignedDriver)
    } else {
        tripLog(tripUUID, "Not Change detected for edit trip")
    }

    var pricePublish = trip.pricePublish

    trip = await getTripRedis(tripUUID)

    editTripOnMSSQL(trip, pricePublish, addressChanges, params?.opCode)
    tripLog(tripUUID, "edit trip success :)")
    return trip
}

async function reProcessPrice4Driver(tripUUID, driverCode) {
    const key = `trip:${tripUUID}`

    var trip = await getTripRedis(tripUUID)

    try {

        if (driverCode) {
            trip.tariffCode = null
            trip.assignedDriver = driverCode
            // await redisDB.hSet(key, "assignedDriver", driverCode)
        }
        var addresses = trip?.addresses;
        if (addresses?.length == 0) {
            var addresses = await getTripAddressesFromMSSQL(trip?.tripCode)
            await redisDB.hSet(key, "addresses", JSON.stringify(addresses) ?? [])
        }
        var oSt = await findSt(addresses[0].lat, addresses[0].lng)

        var tariff = await findTariff(trip?.tariffCode, oSt.stCode, trip?.assignedDriver)

        if (!driverCode) {
            tripLog(tripUUID, "tariff Changed from ", trip?.tariffCode, " to : ", tariff?.tariffCode)
        }

    } catch (e) {
        console.log(e)
    }
    const priceHistory = [...trip?.priceHistory ?? [], trip?.pricePublish]
    await redisDB.hSet(key, "priceHistory", JSON.stringify(priceHistory) ?? [])
    var pricePublish = await processPrice(await getTripRedis(trip?.tripUUID), tariff)
    await redisDB.hSet(key, "pricePublish", JSON.stringify(pricePublish) ?? [])
    trip = await getTripRedis(tripUUID)
    return trip
}

async function reProcessPrice(tripCode, opCode) {

    var trip = await findTripByOldCode(tripCode)
    const key = `trip:${trip?.tripUUID}`

    try {
        var addresses = trip?.addresses;
        if (addresses.length == 0) {
            var addresses = await getTripAddressesFromMSSQL(trip?.tripCode)
            await redisDB.hSet(key, "addresses", JSON.stringify(addresses) ?? [])
        }
        var addressChanges = []
        var oSt = await findSt(addresses[0].lat, addresses[0].lng)
        if (addresses[0].neighbourhoodCode != oSt.stCode) {
            addresses[0].neighbourhoodCode = oSt.stCode;
            addressChanges = [addresses[0]]
            await redisDB.hSet(key, "addresses", JSON.stringify(addresses) ?? [])
        }
        var tariff = await findTariff(trip?.tariffCode)
    } catch (e) {
        console.log(e)
    }
    const priceHistory = [...trip?.priceHistory ?? [], trip?.pricePublish]
    await redisDB.hSet(key, "priceHistory", JSON.stringify(priceHistory) ?? [])
    var pricePublish = await processPrice(await getTripRedis(trip?.tripUUID), tariff)
    await redisDB.hSet(key, "pricePublish", JSON.stringify(pricePublish) ?? [])
    trip = await getTripRedis(trip?.tripUUID)

    editTripOnMSSQL(trip, pricePublish, addressChanges, opCode)
    return trip
}

async function editTripOnMSSQL(tripParams, pricePublish, archiveAddressList, opCode) {
    // ذخیره در MSSQl
    var result = await connections()
        .input('opCode', sql.Int, opCode)
        .input('custMobile', sql.NVarChar, "" + tripParams?.custMobile)
        .input('tripUUID', sql.NVarChar, "" + tripParams?.tripUUID)
        .input('priceDetails', sql.NVarChar, "" + JSON.stringify(pricePublish?.priceDetails))
        .input('addresses', sql.NVarChar, "" + JSON.stringify(tripParams?.addresses))

        .input('totalPrice', sql.Int, pricePublish?.totalPrice)
        .input('archiveAddressList', sql.NVarChar, "" + JSON.stringify(archiveAddressList))
        .input('stopTimeSec', sql.Int, tripParams?.stopTimeSec)
        .input('accessibilities', sql.NVarChar, "" + tripParams?.accessibilities)
        .input('accessibilitiesStr', sql.NVarChar, "" + tripParams?.accessibilitiesStr)

        .input('trafficSec', sql.Int, tripParams?.trafficTimeSec)
        .input('distanceMeter', sql.Int, tripParams?.distanceMeter)
        .input('durationSec', sql.Int, tripParams?.durationTimeSec)
        .input('routePath', sql.NVarChar, "" + tripParams?.routePath)
        .input('routeSummary', sql.NVarChar, "" + tripParams?.routeSummary)

        .input('tariffCode', sql.Int, pricePublish?.tariffCode)
        .input('totalPriceDistance', sql.Int, pricePublish?.totalPriceDistance)
        .input('totalPriceMoving', sql.Int, pricePublish?.totalPriceMoving)
        .input('totalPriceStopping', sql.Int, pricePublish?.totalPriceStopping)
        .input('totalPriceTraffic', sql.Int, pricePublish?.totalPriceTraffic)

        .input('description', sql.NVarChar, "" + tripParams?.desc ?? '')
        .input('permanentDesc', sql.NVarChar, "" + tripParams?.permanentDesc ?? '')
        .input('voipId', sql.NVarChar, "" + tripParams?.voipId)
        .input('custName', sql.NVarChar, "" + tripParams?.custName)

        .execute('Node_Api_Operator_Trip_Edit_V5')
    return result
}

async function copyTrip(tripUUID) {
    var trip = await getTripRedis(tripUUID)
    trip.tripCode = undefined
    trip.tripUUID = randomUUID().toUpperCase()
    saveTripRedis(trip)
    publishTrip(trip.tripUUID, trip?.tariffCode, null, '', trip?.reserveTime, 0)
    return trip.tripUUID
}


async function tripScheduleUpdate(tripCode, driverCode) {
    const trip = await findTripByOldCode(tripCode)
    const { lat: drvLat, lng: drvLng } = await getLastDriverLocation(driverCode) || {}
    const { lat: oLat, lng: oLng } = trip.addresses[0]
    const { lat: d1Lat, lng: d1Lng } = trip.addresses[trip.addresses.length - 1]
    console.log(oLat, oLng)
    console.log(d1Lat, d1Lng)



}


/**
 * 
 * @param {int} driverCode 
 * @returns  {class,degree}
 */
async function drvCode2vehicleType(driverCode) {
    var query = loadQuery("drvCode2VehicleType.sql")
    var result = await connections()
        .input('driverCode', sql.Int, driverCode)
        .query(query)

    return result.recordset[0]
}



/**
 * 
 * @param {*} tripParams 
 * @returns mssql autoencryment Id table
 */
async function saveTrip2MSSQL(tripParams, isInPerson) {

    console.log("ssssssssssss", isInPerson)
    // ذخیره در MSSQl
    var result = await connections()
        .input('custTel', sql.NVarChar, "" + tripParams?.custTel + "")
        .input('custMobile', sql.NVarChar, "" + tripParams?.custMobile + "")
        .input('custName', sql.NVarChar, "" + tripParams?.custName + "")
        .input('desc', sql.NVarChar, "" + tripParams?.desc + "")
        .input('permanentDesc', sql.NVarChar, "" + tripParams?.permanentDesc + "")
        .input('voipId', sql.NVarChar, "" + tripParams?.voipId + "")
        .input('tripUUID', sql.NVarChar, "" + tripParams?.tripUUID + "")
        .input('accessibilitiesStr', sql.NVarChar, "" + tripParams?.accessibilitiesStr + "")
        .input('accessibilities', sql.NVarChar, "" + tripParams?.accessibilities + "")
        .input('routePath', sql.NVarChar, "" + tripParams?.routePath + "")
        .input('routeSummary', sql.NVarChar, "" + tripParams?.routeSummary + "")
        .input('discountCode', sql.NVarChar, "" + tripParams?.discountCode + "")
        .input('vehicleClass', sql.Int, tripParams?.vehicleClass)
        .input('fareAlternative', sql.Int, tripParams?.fareAlternative)
        .input('fareExtra', sql.Int, tripParams?.fareExtra)
        .input('fareMinimum', sql.Int, tripParams?.fareMinimum)
        .input('agentType', sql.Int, tripParams?.agentType)
        .input('durationTimeSec', sql.Int, tripParams?.durationTimeSec)
        .input('stopTimeSec', sql.Int, tripParams?.stopTimeSec)
        .input('trafficTimeSec', sql.Int, tripParams?.trafficTimeSec)
        .input('payType', sql.Int, tripParams?.payType)
        .input('opCode', sql.Int, tripParams?.opCode)
        .input('targetDriverCode', sql.Int, tripParams?.targetDriverCode)
        .input('distanceMeter', sql.Int, tripParams?.distanceMeter)
        .input('gender', sql.Int, tripParams?.gender)
        .input('subscriptionCode', sql.Int, tripParams?.subscriptionCode)
        .input('payablePrice', sql.Int, tripParams?.pricePublish?.payablePrice)
        .input('totalPrice', sql.Int, tripParams?.pricePublish?.totalPrice)
        .input('totalPriceDistance', sql.Int, tripParams?.pricePublish?.totalPriceDistance)
        .input('totalPriceMoving', sql.Int, tripParams?.pricePublish?.totalPriceMoving)
        .input('totalPriceStopping', sql.Int, tripParams?.pricePublish?.totalPriceStopping)
        .input('totalPriceTraffic', sql.Int, tripParams?.pricePublish?.totalPriceTraffic)
        .input('tariffCode', sql.Int, tripParams?.pricePublish?.tariffCode)
        .input('priceDetails', sql.NVarChar, "" + JSON.stringify(tripParams?.pricePublish.priceDetails) + "")
        .input('addresses', sql.NVarChar, "" + JSON.stringify(tripParams?.addresses) + "")
        .input('isInPerson', sql.Int, isInPerson)

        .input('reserveTime', sql.Numeric(18, 0), tripParams?.reserveTime / 1000)
        .execute('Node_Api_Operator_Trip_Insert_V5')


        console.log(result.recordset)
    if (result.recordset) {
        return result.recordset[0]?.tripCode
    } else {
        throw new Error("ثبت نهایی سفر با خطا مواجه گردید")
    }
}

async function findTripByOldCode(tripCode) {
    const tripUUID = await redisDB.get(`tripCode:${tripCode}`);

    if (!tripUUID) {
        console.log("trip is not find in REDIS", tripCode);
        return await loadFromMSSQL2Redis(tripCode);
    }

    const key = `trip:${tripUUID}`;
    const trip = await redisDB.hGetAll(key);

    if (!trip || Object.keys(trip).length === 0) {
        // ایندکس وجود دارد ولی اطلاعات سفر حذف شده است
        await redisDB.del(`tripCode:${tripCode}`);
        return await loadFromMSSQL2Redis(tripCode);
    }

    let addresses = [];

    try {
        addresses = JSON.parse(trip.addresses || "[]");
    } catch {
        addresses = [];
    }

    if (!Array.isArray(addresses) || addresses.length === 0) {
        addresses = await getTripAddressesFromMSSQL(tripCode);

        await redisDB.hSet(
            key,
            "addresses",
            JSON.stringify(addresses)
        );
    }

    return {
        ...trip,
        addresses
    };
}

//casting point part
function calcAirDistance(lat1, lon1, lat2, lon2) {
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
            if (calcAirDistance(item?.lat, item?.lng, 36.2880109237874, 59.60878731203374) < 430) {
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
            if (calcAirDistance(item?.lat, item?.lng, 36.291111475300994, 59.614357402393466) < 250) {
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
            if (calcAirDistance(item?.lat, item?.lng, 36.31508665237773, 59.54056807562972) < 100) {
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
            if (calcAirDistance(item?.lat, item?.lng, 36.28619398164402, 59.55616289986207) < 100) {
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
            if (calcAirDistance(item?.lat, item?.lng, 36.2558567301932, 59.598687229343994) < 100) {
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
            if (calcAirDistance(item?.lat, item?.lng, 36.31155043833698, 59.653441444137286) < 100) {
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
            if (calcAirDistance(item?.lat, item?.lng, 36.283810957235744, 59.61213703524564) < 100) {
                return {
                    ...item
                    , lat: 36.27888585180824
                    , lng: 59.60793021095671
                };

            }
            return item;
        })
    } catch (e) {
        return addresses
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

const round6 = (value) => Number(Number(value).toFixed(6));

const normalizeAddress = (value) => {
    return String(value ?? "")
        .replace(/ي/g, "ی")
        .replace(/ى/g, "ی")
        .replace(/ك/g, "ک")
        .replace(/\u200c/g, " ")
        .replace(/\s+/g, " ")
        .trim();
};

function compareAddressLocations(oldList, newList) {
    const changes = [];
    try {
        if (!Array.isArray(oldList)) {
            throw new Error("oldList must be an array");
        }

        if (!Array.isArray(newList)) {
            throw new Error("newList must be an array");
        }

        const maxLength = Math.max(oldList?.length, newList?.length);

        for (let i = 0; i < maxLength; i++) {
            const oldItem = oldList[i];
            const newItem = newList[i];

            // آدرس اضافه شده
            if (!oldItem && newItem) {
                changes.push({
                    index: i,
                    type: "ADDED",
                    new: {
                        lat: newItem.lat,
                        lng: newItem.lng,
                        fullAddress: newItem.fullAddress
                    }
                });

                continue;
            }

            // آدرس حذف شده
            if (oldItem && !newItem) {
                changes.push({
                    index: i,
                    type: "REMOVED",
                    old: {
                        lat: oldItem.lat,
                        lng: oldItem.lng,
                        fullAddress: oldItem.fullAddress
                    }
                });

                continue;
            }



            // فقط موقعیت را مقایسه کن
            if (
                round6(oldItem.lat) !== round6(newItem.lat) ||
                round6(oldItem.lng) !== round6(newItem.lng) ||
                normalizeAddress(oldItem.fullAddress) !== normalizeAddress(newItem?.fullAddress)
            ) {
                changes.push({
                    index: i,
                    type: "CHANGED",
                    old: {
                        lat: oldItem.lat,
                        lng: oldItem.lng,
                        fullAddress: oldItem.fullAddress
                    },

                    new: {
                        lat: newItem.lat,
                        lng: newItem.lng,
                        fullAddress: newItem.fullAddress
                    }
                });
            }


        }
        return {
            isSame: changes.length === 0,
            changes
        };
    } catch (e) {
        return {
            isSame: false,
            changes
        };
    }

}

async function test(params) {

    // var percent = getSecInTimeRange(22, 6, 1791482026120, 3000)

    // console.log("hello", await hourMin2Date(10, 23))
    // console.log("hello", await hourMin2Date(23, 23))
    // console.log("hello", await hourMin2Date(16, 23))
    // console.log("hello", await toLocalISOString(hourMin2Date(1, 0)))


    console.log(await toLocalISOString(new Date(Number(hourMin2Date(1, 0)))))
    console.log(await toLocalISOString(new Date(Number(hourMin2Date(21, 0)))))
    console.log(new Date(Number(hourMin2Date(1, 0))))
    console.log(new Date(Number(hourMin2Date(21, 0))))
    // return await loadFromMSSQL2Redis(500)
}

async function loadFromMSSQL2Redis(tripCode, tripUUID) {
    try {
        var query = loadQuery("trip_get.sql");
        var result = await connections()
            .input('tripCode', sql.Int, tripCode)
            .input('tripUUID', sql.UniqueIdentifier, tripUUID)
            .query(query)

        if (!tripCode) {
            tripCode = result?.tripCode
        }

        var addresses = await getTripAddressesFromMSSQL(tripCode)
        var trip = { ...result?.recordset[0], addresses: addresses }

        await saveTripRedis(trip)
        var key = `trip:${trip?.tripUUID}`

        await redisDB.expire(key, 24 * 60 * 60);
        await redisDB.set(`tripCode:${tripCode}`, trip.tripUUID);
        return trip

    } catch (e) {
        console.log(e)
        return undefined
    }
}

async function getTripAddressesFromMSSQL(tripCode) {
    try {
        var query = loadQuery("trip_addresses.sql");
        var result = await connections()
            .input('tripCode', sql.Int, tripCode)
            .query(query)

        return result?.recordset
    } catch (e) {
        console.log(e)
        return []
    }
}

function tripLog(tripUUID, ...message) {
    //var now = new Date()
    //console.log("TRIP ==> ", log.FgBlue, tripUUID, log.FgRed, now.toLocaleString(), log.FgWhite, ...message)
}



module.exports = {
    addTrip,
    findSt,
    editTripHandler,
    processTrip,
    processMetrics,
    reProcessPrice4Driver,
    publishTrip,
    copyTrip,
    addAndProcessTrip,
    getTripRedis,
    findTariff,
    filterTariff,
    findTripByOldCode,
    test,
    cancelTrip,
    reProcessPrice,
    tripScheduleUpdate,
    KEY_PHONE,
    KEY_APP,
    KEY_TAXI_METER
}