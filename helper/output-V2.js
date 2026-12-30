const basic = require("../config/basic")
const validation = require("./validation")
var { validationResult } = require('express-validator');
const { is } = require("express/lib/request");
const log = require("./log");

const ExcelJS = require('exceljs');
const { en2fa } = require("../config/dictionary");

function response(req, res, object) {
    logOutput(req, object, 200)
    try {
        res?.removeHeader('Transfer-Encoding');
        res?.removeHeader('X-Powered-By');
        res?.removeHeader('Server');
    } catch (e) {
    }
    res.status(200).send(object)
}

async function excelResponse(req, res, list) {
    try {
        const workbook = new ExcelJS.Workbook();
        const worksheet = workbook.addWorksheet('Report');

        if (list.length > 0) {
            const keys = Object.keys(list[0]);

            // اضافه کردن جدول واقعی
            worksheet.addTable({
                name: 'DataTable',
                ref: 'A1',
                headerRow: true,
                totalsRow: false,
                style: {
                    theme: 'TableStyleMedium9', // تم رنگی جدول (قابل تغییر)
                    showRowStripes: true,       // رنگ راه‌راه بین ردیف‌ها
                },
                columns: keys.map((key) => ({
                    name: en2fa(key), // نام فارسی ستون‌ها
                    filterButton: true, // دکمه فیلتر فعال
                })),
                rows: list.map((item) => keys.map((key) => item[key] ?? '')),
            });

            // تنظیم عرض ستون‌ها بر اساس داده‌ها
            worksheet.columns = keys.map(() => ({ width: 20 }));
        }

        // تنظیم استایل فونت برای کل Sheet
        worksheet.eachRow((row, rowNumber) => {
            row.eachCell((cell) => {
                cell.alignment = { vertical: 'middle', horizontal: 'center' };
                cell.font = { name: 'B Nazanin', size: 12 };

                // رنگ خاص برای ردیف عنوان (Header)
                if (rowNumber === 1) {
                    cell.font = { bold: true, color: { argb: 'FFFFFFFF' }, name: 'B Nazanin', size: 14 };
                    cell.fill = {
                        type: 'pattern',
                        pattern: 'solid',
                        fgColor: { argb: 'FF1F4E78' }, // آبی تیره
                    };
                }
            });
        });

        // ارسال فایل به کاربر
        res.setHeader(
            'Content-Type',
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
        );
        res.setHeader('Content-Disposition', 'attachment; filename=report.xlsx');
        res.removeHeader('Transfer-Encoding');
        res.removeHeader('X-Powered-By');
        res.removeHeader('Server');

        await workbook.xlsx.write(res);
        res.end();
    } catch (err) {
        error(req, res, 'Error generating Excel file', err);
    }
}


async function excelResponsePaged_deprecate(req, res, params, fetchPage) {

    res.setHeader(
        'Content-Type',
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
    );

    res.setHeader(
        'Content-Disposition',
        'attachment; filename=report.xlsx'
    );

    const workbook = new ExcelJS.stream.xlsx.WorkbookWriter({
        stream: res,
        useStyles: true
    });

    const worksheet = workbook.addWorksheet('Report');

    const pageSize = 10000;

    let page = 0;
    let headerCreated = false;

    while (true) {

        const rows = await fetchPage(page, pageSize,true, params);

        if (!rows || rows.length === 0)
            break;

        if (!headerCreated) {

            const keys = Object.keys(rows[0]);

            worksheet.columns = keys.map(key => ({
                header: en2fa(key),
                key,
                width: 20
            }));

            const headerRow = worksheet.getRow(1);

            headerRow.eachCell(cell => {
                cell.alignment = {
                    vertical: 'middle',
                    horizontal: 'center'
                };

                cell.font = {
                    bold: true,
                    color: { argb: 'FFFFFFFF' }
                };

                cell.fill = {
                    type: 'pattern',
                    pattern: 'solid',
                    fgColor: { argb: 'FF1F4E78' }
                };
            });

            headerRow.commit();

            headerCreated = true;
        }

        for (const rowData of rows) {

            const row = worksheet.addRow(rowData);

            row.eachCell(cell => {
                cell.alignment = {
                    vertical: 'middle',
                    horizontal: 'center'
                };
            });

            row.commit();
        }

        page++;

        // کمک به GC
        rows.length = 0;
    }

    worksheet.commit();
    await workbook.commit();
    console.log("EXCEL END WRITE");
}

async function excelResponsePaged(req, res, params, fetchPage) {

    res.setHeader(
        'Content-Type',
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
    );

    res.setHeader(
        'Content-Disposition',
        'attachment; filename=report.xlsx'
    );

    const workbook = new ExcelJS.stream.xlsx.WorkbookWriter({
        stream: res
    });

    const worksheet = workbook.addWorksheet('Report');

    const pageSize = 10000;
    let page = 0;
    let headerCreated = false;

    while (true) {

        const rows = await fetchPage(page, pageSize, true, params);

        if (!rows || rows.length === 0)
            break;

        if (!headerCreated) {

            const keys = Object.keys(rows[0]);

            worksheet.columns = keys.map(key => ({
                header: en2fa(key),
                key,
                width: 20
            }));

            headerCreated = true;
        }

        for (const rowData of rows) {
            worksheet.addRow(rowData).commit();
        }

        page++;
    }

    worksheet.commit();

    await workbook.commit();

    console.log("EXCEL END WRITE");
}


function responseFailed(req, res, title, message, fullMessage) {
    var result = {
        title,
        message,
        fullMessage
    }
    logOutput(req, result, "405 response error")

    try {
        res?.removeHeader('Transfer-Encoding');
        res?.removeHeader('X-Powered-By');
        res?.removeHeader('Server');
    } catch (e) {
    }
    res.status(405).send(result)
}

function error(req, res, message, fullMessage) {
    var temp = {
        message: message,
        title: 'خطا',
        fullMessage: process.env.FullErrorLogs == 1 ? fullMessage : ''
    }
    logOutput(req, temp, "400 bad request")
    try {
        res?.removeHeader('Transfer-Encoding');
        res?.removeHeader('X-Powered-By');
        res?.removeHeader('Server');
    } catch (e) {
    }
    res?.status(400).send(temp)
}

function validationError(req, res, next) {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
        var output = {
            fullMessage: errors.array().map(error => {
                return {
                    'field': error.path,
                    'msg': error.msg,
                }
            })
            , message: errors.array()[0].msg
            , title: 'خطا',
            errorCode: 421

        }
        logOutput(req, output, "421 validation error")

        try {
            res?.removeHeader('Transfer-Encoding');
            res?.removeHeader('X-Powered-By');
            res?.removeHeader('Server');
        } catch (e) {
        }
        return res.status(421).json(output);
    }
    next();
}

function permissionDenied(req, res, next) {
    if (!true) {
        var output = {
            message: 'شما مجاز به استفاده از این بخش نیستید'
            , title: 'عدم دسترسی'
        }
        logOutput(req, output, "423 access error")
        try {
            res?.removeHeader('Transfer-Encoding');
            res?.removeHeader('X-Powered-By');
            res?.removeHeader('Server');
        } catch (e) {
        }
        return res.status(423).json(output);
    }
    next()
}


function unauthorizedError(req, res) {
    var output = {
        message: 'دسترسی شما منقضی شده است'
        , title: 'دسترسی منقضی شده'
    }
    // logOutput(req, output, "401 invalid user error")
    try {
        res?.removeHeader('Transfer-Encoding');
        res?.removeHeader('X-Powered-By');
        res?.removeHeader('Server');
    } catch (e) {
    }
    return res.status(401).json(output);
}

function accessError(req, res, rt) {
    var output = {
        message: 'دسترسی شما به برنامه غیر فعال شده است لطفا مجدد وارد شوید'
        , title: 'اتمام مجوز زمان فعالیت'
        , checkedToken: rt
    }

    logOutput(req, output, "403 unauthorized error")
    try {
        res?.removeHeader('Transfer-Encoding');
        res?.removeHeader('X-Powered-By');
        res?.removeHeader('Server');
    } catch (e) {
    }
    return res.status(403).json(output);
}

function logOutput(req, output, message) {

    try {
        var date = new Date();
        var time = date.getMonth() + '-' + date.getDate() + ' ' + date.getHours() + ':' + date.getMinutes() + ':' + date.getSeconds();
        var ip = req.headers['x-forwarded-for'] || req.socket.remoteAddress
        if (message == 200) {
            try {
                if (req?.originalUrl.includes("/api/customer")) {
                    if (process.env.CustomerLog == 0)
                        return
                }
                if (req?.originalUrl.includes("/api/driver")) {
                    if (process.env.DriverLog == 0)
                        return
                }
                if (req?.originalUrl.includes('/api/operator')) {
                    if (process.env.OperatorLog == 0)
                        return
                }
                if (req?.originalUrl.includes('/api/panel')) {
                    if (process.env.PanelLog == 0)
                        return
                }
                if (req?.originalUrl.includes('/internal/api')) {
                    if (process.env.InternalLog == 0)
                        return
                }
                if (req?.originalUrl.includes('/api/survey')) {
                    if (process.env.SurveyLog == 0)
                        return
                }
            } catch (e) {

            }
            console.log(' ' + time, 'path   : ', log.FgYellow, req.method, log.FgRed, ip, log.FgWhite, req.originalUrl)
            log.green(time, '****************** 200 success *********************')
        }
        else {
            console.log(' ' + time, 'path   : ', log.FgYellow, req.method, log.FgRed, ip, log.FgWhite, req.originalUrl)
            log.white(time, 'body   : ', req.body)
            log.white(time, 'params : ', req.query)
            log.white(time, 'token   : ', req.headers['x-auth-token'])
            log.white(time, 'output   : ', output)
            log.red(time, `****************** ${message} *********************`)
        }

    } catch (e) {
    }
}

module.exports = {
    error: error,
    response: response,
    excelResponse: excelResponse,
    responseFailed: responseFailed,
    validationError: validationError,
    accessError: accessError,
    unauthorizedError: unauthorizedError,
    permissionDenied: permissionDenied,
    excelResponsePaged: excelResponsePaged
}










