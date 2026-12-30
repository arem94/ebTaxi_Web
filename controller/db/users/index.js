const fs = require('fs');
const path = require('path');
const connections = require('../../../config/sqlConnections');
var sql = require('mssql');
const zxcvbn = require('zxcvbn');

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
async function getUsers(offset, pageSize, persianTitle, params) {

    const query = loadQuery('user_list.sql');
    console.log(params)
    const res = await connections()
        .input('userCode', sql.Int, params?._userCode)
        .input('companyCode', sql.Int, params?._companyCode)
        .input('offset', sql.Int, offset)
        .input('pageSize', sql.Int, pageSize)
        .input('searchTerm', sql.NVarChar, params?.searchTerm)
        .input('showOnlyActive', sql.Int, params?.showOnlyActive)
        .query(query)

    var result = res?.recordset
    console.log(result)
    return result
}

async function userLogin(params) {

    const query = loadQuery('user_login.sql');
    const res = await connections()
        .input('username', sql.NVarChar, params?.username)
        .input('password', sql.NVarChar, params?.password)
        .input('ipv4', sql.NVarChar, params?.ipv4)
        .input('userAgent', sql.NVarChar, params?.userAgent)
        .query(query)

    var result = res?.recordset[0]

    return result
}
async function checkUser(params) {

    const query = loadQuery('user_check.sql');
    const res = await connections()
        .input('userCode', sql.Int, params?.userCode)
        .input('ipv4', sql.NVarChar, params?.ipv4)
        .input('userAgent', sql.NVarChar, params?.userAgent)
        .query(query)

    var result = res?.recordset[0]
    return result
}

async function isUsernameValidation(username) {

    const query = `select count(*) as cnt from  ManageTaxi.dbo.users where UPPER(username) = UPPER('${username}')`;
    const res = await connections().query(query)
    var cnt = res?.recordset[0].cnt
    if (cnt > 0) {
        return false
    } else {
        return true
    }
}


async function userVerify(params) {

    const query = loadQuery('user_verify.sql');
    const res = await connections()
        .input('username', sql.NVarChar, params?.username)
        .input('password', sql.NVarChar, params?.password)
        .input('ipv4', sql.NVarChar, params?.ipv4)
        .input('userAgent', sql.NVarChar, params?.userAgent)
        .input('verifyCode', sql.NVarChar, params?.verifyCode)
        .query(query)

    var result = res?.recordset[0]
    return result
}

async function userDetails(params) {
    const query = loadQuery('user_details.sql');
    const res = await connections()
        .input('userCode', sql.NVarChar, params?.userCode)
        .query(query)

    var result = res?.recordset[0]
    return result
}

async function addUser(params) {

    const query = loadQuery('user_add.sql');
    const res = await connections()

        .input('fullName', sql.NVarChar(50), params.fullName)
        .input('mobile', sql.NVarChar(15), params.mobile)
        .input('natCode', sql.NVarChar(10), params.natCode)
        .input('relation', sql.NVarChar(50), params.relation)
        .input('address', sql.NVarChar(150), params.address)
        .input('iban', sql.NVarChar, params.iban)

        .input('username', sql.NVarChar(50), params.username)
        .input('password', sql.NVarChar(500), params.password)
        .input('ipFilter', sql.NVarChar(500), params.ipFilter)

        .input('twoStepVerify', sql.TinyInt, params.twoStepVerify)
        .input('enablePanel', sql.Bit, params.enablePanel)
        .input('enableDirectCall', sql.Bit, params.enableDirectCall)
        .input('enableListenCall', sql.Bit, params.enableListenCall)
        .input('enableSendServiceToTaxi', sql.Bit, params.enableSendServiceToTaxi)
        .input('enableSupport', sql.Bit, params.enableSupport)
        .input('enableViewStations', sql.Bit, params.enableViewStations)
        .input('enableTrackingFeedback', sql.Bit, params.enableTrackingFeedback)

        .input('lineCode', sql.Int, params.lineCode)
        .input('defStCode', sql.Int, params.defStCode)
        .input('companyCode', sql.Int, params.companyCode)
        .input('mandatoryQue', sql.NVarChar, params.mandatoryQue + "")
        .input('unauthorizedQue', sql.NVarChar, params.unauthorizedQue + "")

        .input('userGroupCode', sql.Int, params.userGroupCode)
        .input('parentUser', sql.Int, params._userCode)
        .query(query)

    return { status: true }
}

async function editUser(params) {

    const query = loadQuery('user_edit.sql');
    console.log(params.enableTrackingFeedback)
    const res = await connections()

        .input('userCode', sql.Int, params.userCode)
        .input('fullName', sql.NVarChar(50), params.fullName)
        .input('mobile', sql.NVarChar(15), params.mobile)
        .input('natCode', sql.NVarChar(10), params.natCode)
        .input('relation', sql.NVarChar(50), params.relation)
        .input('address', sql.NVarChar(150), params.address)
        .input('iban', sql.NVarChar, params.iban)

        .input('username', sql.NVarChar(50), params.username)
        .input('password', sql.NVarChar(500), params.password)
        .input('ipFilter', sql.NVarChar(500), params.ipFilter)
        .input('enableTrackingFeedback', sql.Bit, params.enableTrackingFeedback)

        .input('twoStepVerify', sql.TinyInt, params.twoStepVerify)
        .input('enablePanel', sql.Bit, params.enablePanel)
        .input('enableDirectCall', sql.Bit, params.enableDirectCall)
        .input('enableListenCall', sql.Bit, params.enableListenCall)
        .input('enableSendServiceToTaxi', sql.Bit, params.enableSendServiceToTaxi)
        .input('enableSupport', sql.Bit, params.enableSupport)
        .input('enableViewStations', sql.Bit, params.enableViewStations)

        .input('lineCode', sql.Int, params.lineCode)
        .input('defStCode', sql.Int, params.defStCode)
        .input('companyCode', sql.Int, params.companyCode)
        .input('mandatoryQue', sql.NVarChar, params.mandatoryQue + "")
        .input('unauthorizedQue', sql.NVarChar, params.unauthorizedQue + "")
        .input('userGroupCode', sql.Int, params.userGroupCode)
        .query(query)

    return { status: true }
}
async function userBlockOptions() {

    const query = loadQuery('user_block_options.sql');
    const res = await connections()
        .query(query)

    return res?.recordset
}
async function userBlok(params) {

    const query = loadQuery('user_block.sql');

    const res = await connections()
        .input('userCode', sql.Int, params.userCode)
        .input('reasonCode', sql.Int, params.reasonCode)
        .input('description', sql.NVarChar, params.description)
        .input('blockedBy', sql.Int, params._userCode)
        .input('toTime', sql.NVarChar, params.toTime)

        .query(query)

    return res?.recordset
}
async function userBlockRemove(params) {

    const query = loadQuery('user_block_Remove.sql');
    const res = await connections()
        .input('userCode', sql.Int, params.userCode)
        .input('unblockedBy', sql.Int, params._userCode)
        .query(query)

    return res?.recordset
}

async function userReportStatus(params) {

    const query = loadQuery('user_report_status.sql');
    const res = await connections()
        .input('userCode', sql.Int, params.userCode)
        .query(query)

    return res?.recordset
}

async function userReportLogin(params) {

    const query = loadQuery('user_report_login.sql');
    const res = await connections()
        .input('userCode', sql.Int, params.userCode)
        .query(query)

    return res?.recordset
}

async function userCheckOldPassword(userCode, oldPassword) {
    const query = loadQuery('user_check_old_password.sql');
    const res = await connections()
        .input('userCode', sql.Int, userCode)
        .input('oldPassword', sql.NVarChar, oldPassword)
        .query(query)

    return (res?.recordset?.status == 1)
}

async function userChangePassword(params) {
    const query = loadQuery('user_change_password.sql');
    await connections()
        .input('userCode', sql.Int, params.userCode)
        .input('password', sql.NVarChar, params.password)
        .query(query)
}

async function getPasswordPolicy4Panel() {
    const result = await connections().query(`
        SELECT TOP (1) *
        FROM ManageTaxi.dbo.passwordPolicy
        WHERE targetApp = 'PANEL'
    `);

    if (!result.recordset.length) {
        return {
            minLength: 8,
            maxLength: 20,
            requireEnglishLetter: 1,
            requireNumber: 1,
            requireSpecialChar: 1,
            requireUppercase: 1,
            requireLowercase: 1,
            minStrength: 3
        }
    }

    return result.recordset[0];
}


const validatePassword = async (password) => {
    const policy = await getPasswordPolicy4Panel();

    const errors = [];

    if (password.length < policy.minLength) {
        errors.push('رمز عبور کوتاه است');
    }

    if (!/[a-zA-Z]/.test(password) && policy.requireEnglishLetter == 1) {
        errors.push('رمز عبور باید شامل حروف انگلیسی باشد');
    }

    if (!/[A-Z]/.test(password) && policy.requireUppercase == 1) {
        errors.push('رمز عبور باید شامل حرف بزرگ انگلیسی باشد');
    }


    if (!/[a-z]/.test(password) && policy.requireLowercase == 1) {
        errors.push('رمز عبور باید شامل حرف کوچک انگلیسی باشد');
    }

    if (!/[0-9]/.test(password) && policy.requireNumber == 1) {
        errors.push('رمز عبور باید شامل عدد باشد');
    }

    if (!/[^a-zA-Z0-9]/.test(password) && policy.requireSpecialChar == 1) {
        errors.push('رمز عبور باید شامل کاراکتر خاص باشد');
    }

    const result = zxcvbn(password);

    if (result.score < policy.minStrength) {
        errors.push('رمز عبور ضعیف است. لطفاً رمز پیچیده‌تری انتخاب کنید');
    }


    return errors;
};
// const validatePassword = async (password) => {
//     const policy = await getPasswordPolicy4Panel();

//     const errors = [];

//     if (
//         password.length < policy.minLength ||
//         password.length > policy.maxLength
//     ) {
//         errors.push(
//             `رمز عبور باید بین ${policy.minLength} تا ${policy.maxLength} کاراکتر باشد`
//         );
//     }

//     const rules = [
//         {
//             enabled: policy.requireEnglishLetter,
//             regex: /[a-zA-Z]/,
//             message: 'شامل حروف انگلیسی باشد'
//         },
//         {
//             enabled: policy.requireNumber,
//             regex: /[0-9]/,
//             message: 'شامل عدد باشد'
//         },
//         {
//             enabled: policy.requireSpecialChar,
//             regex: /[^a-zA-Z0-9\s]/,
//             message: 'شامل کاراکتر خاص باشد'
//         },
//         {
//             enabled: policy.requireUppercase,
//             regex: /[A-Z]/,
//             message: 'شامل حرف بزرگ انگلیسی باشد'
//         },
//         {
//             enabled: policy.requireLowercase,
//             regex: /[a-z]/,
//             message: 'شامل حرف کوچک انگلیسی باشد'
//         }
//     ];

//     for (const rule of rules) {
//         if (rule.enabled && !rule.regex.test(password)) {
//             errors.push(`رمز عبور باید ${rule.message}`);
//         }
//     }

//     const result = zxcvbn(password);

//     if (result.score < policy.minStrength) {
//         errors.push('رمز عبور ضعیف است. لطفاً رمز پیچیده‌تری انتخاب کنید');
//     }

//     if (errors.length) {
//         throw new Error(errors.join('\n'));
//     }

//     return true;
// };

module.exports = {
    getUsers,
    userLogin,
    userVerify,
    addUser,
    editUser,
    userDetails,
    userBlockOptions,
    userBlockRemove,
    userReportLogin,
    userReportStatus,
    userBlok,
    userChangePassword,
    userCheckOldPassword,
    isUsernameValidation,
    validatePassword,
    checkUser
}