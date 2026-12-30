const fs = require('fs');
const path = require('path');
const connections = require('../../../config/sqlConnections');
var sql = require('mssql');

const cache = {};

function loadQuery(fileName) {

    // if (cache[fileName]) {
    cache[fileName] = fs.readFileSync(
        path.join(__dirname, './queries', fileName),
        'utf8'
    );
    // }

    return cache[fileName];
}

/**
 * نمایش جرییات بازخورد
 * @param {int} feedbackCode 
 * @returns 
 */
async function feedbackDetails(feedbackCode) {
    const query = loadQuery('feedback_details.sql');
    const res = await connections()
        .input('feedbackCode', sql.Int, feedbackCode)
        .query(query)
    return res?.recordset[0]
}

/**
 * افزودن بازخورد جدید
 * @param {string} ratingItems به صورت به هم چسبیده با کاما از هم تفکیک میشود
 * @param {string} description توضیحات
 * @param {int} tripCode 
 * @param {int} opCode 
 * @param {string} voiceId کد صدای تماس گرفته شده
 * @param {string} callerNumber شماره تماس گیرنده
 * @returns 
 */
async function feedbackAdd(params) {
    const query = loadQuery('feedback_add.sql');
    const res = await connections()
        .input('ratingItems', sql.NVarChar, params.ratingItems)
        .input('description', sql.NVarChar, params.description)
        .input('tripCode', sql.Int, params.tripCode)
        .input('opCode', sql.Int, params.opCode)
        .input('voiceId', sql.NVarChar, params.voiceId)
        .input('callerNumber', sql.NVarChar, params.callerNumber)
        .input('score', sql.NVarChar, params.score)
        .query(query)
    return res?.recordset[0]
}

/**
 * دریافت لیست بازخورد های پیگیری نشده
 * @param {int} opCode
 * @returns 
 */
async function feedbackUntrack(params) {
    const query = loadQuery('feedback_untrack.sql');
    const res = await connections()
        .input('opCode', sql.Int, params.opCode)
        .query(query)
    return res?.recordset
}

/**
 * دریافت لیست بازخورد های در حال پیگیری 
 * @param {int} opCode
 * @returns 
 */
async function feedbackFollowup(params) {
    const query = loadQuery('feedback_followup.sql');
    const res = await connections()
        .input('opCode', sql.Int, params.opCode)
        .query(query)
    return res?.recordset
}

/**
 * ثبت اتمام پیگیری بازخورد های منفی
 * @param {int} opCode
 * @param {int} feedbackCode
 * @param {int} actionType
 * @param {string} ratingItems
 * @param {string} description
 * @returns 
 */
async function feedbackFinished(params) {
    const query = loadQuery('feedback_finished.sql');
    const res = await connections()
        .input('opCode', sql.Int, params.opCode)
        .input('feedbackCode', sql.Int, params.feedbackCode)
        .input('actionType', sql.Int, params.actionType)
        .input('ratingItems', sql.NVarChar, params.ratingItems)
        .input('description', sql.NVarChar, params.description)
        .query(query)

    return res?.recordset[0]
}


/**
 * شروع پیگیری بازخورد منفی
 * @param {int} opCode
 * @param {int} feedbackCode
 * @returns 
 */
async function feedbackAccept(params) {
    const query = loadQuery('feedback_accept.sql');
    const res = await connections()
        .input('opCode', sql.Int, params.opCode)
        .input('feedbackCode', sql.Int, params.feedbackCode)
        .query(query)
    return res?.recordset[0]
}
/**
 * شروع پیگیری بازخورد منفی
 * @param {int} opCode
 * @param {int} feedbackCode
 * @returns 
 */
async function getRatingitems(params) {

    const query = loadQuery('feedback_ratingitems.sql');
    const res = await connections()
        .input('tripCode', sql.Int, params.tripCode)
        .input('score', sql.Int, params.score)
        .query(query)

    return res?.recordset
}



/**
 * شروع پیگیری بازخورد منفی
 * @param {int} opCode
 * @param {int} tripCode
 * @returns 
 */
async function feedbackReports(offset, pageSize, persianTitle, params) {
    const query = loadQuery('feedback_reports.sql');
    const res = await connections()
        .input('opCode', sql.Int, params.opCode)
        .input('offset', sql.Int, offset)
        .input('pageSize', sql.Int, pageSize)
        .input('tripCode', sql.Int, params.tripCode)
        .query(query)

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
}

async function feedbackReportsResult(feedbackCode) {
    const query = loadQuery('feedback_report_result.sql');
    const res = await connections()
        .input('feedbackCode', sql.Int, feedbackCode)
        .query(query)
    var result = res?.recordset
    return result
}

module.exports = {
    feedbackFinished,
    feedbackFollowup,
    feedbackUntrack,
    feedbackAdd,
    feedbackAccept,
    feedbackDetails,
    getRatingitems,
    feedbackReports,
    feedbackReportsResult
}