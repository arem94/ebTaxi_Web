const basic = require("../config/basic")
const validation = require("./validation")
var { validationResult } = require('express-validator');
const { is } = require("express/lib/request");
const log = require("./log");


function response(req, res, object, status) {
    if (status !== false)
        status = true;
    var temp = {
        status: status,
        result: object
    }
    logOutput(req, temp, 200)
    res.removeHeader('Transfer-Encoding');
    res.removeHeader('X-Powered-By');
    res.removeHeader('Server');
    res.status(200).send(temp)
}

function error200(req, res, message, object) {
    var temp = {
        status: false,
        contant: message,
        title: 'خطا',
        errors: object
    }
    logOutput(req, temp, "200 response error")
    res.removeHeader('Transfer-Encoding');
    res.removeHeader('X-Powered-By');
    res.removeHeader('Server');
    res.status(200).send(temp)
}

function error(res, message, object, req) {
    var temp = {
        status: false,
        contant: message,
        title: 'خطا',
        errors: object
    }
    logOutput(req, temp, "400 bad request")
    res?.removeHeader('Transfer-Encoding');
    res?.removeHeader('X-Powered-By');
    res?.removeHeader('Server');
    res?.status(400).send(temp)
}

function validationError(req, res, next) {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
        var output = {
            errors: errors.array().map(error => {
                return {
                    'field': error.param,
                    'msg': error.msg
                }
            })
            , content: 'اطلاعات وارد شده معتبر نمیباشد'
            , title: 'Oooops...',
            status: false
        }
        logOutput(req, output, "421 validation error")
        res.removeHeader('Transfer-Encoding');
        res.removeHeader('X-Powered-By');
        res.removeHeader('Server');
        return res.status(421).json(output);
    }
    next();
}

function accessError(req, res, next) {
    if (!true) {
        var output = {
            status: false
            , content: 'شما مجاز به استفاده از این بخش نیستید'
            , title: 'عدم دسترسی'
        }
        logOutput(req, output, "423 access error")
        res.removeHeader('Transfer-Encoding');
        res.removeHeader('X-Powered-By');
        res.removeHeader('Server');
        return res.status(423).json(output);
    }
    next()
}


function invalidUserError(res, req) {
    var output = {
        status: false
        , content: 'کاربری شما غیر مجاز است'
        , title: 'عدم دسترسی'
    }
    logOutput(req, output, "401 invalid user error")
    res.removeHeader('Transfer-Encoding');
    res.removeHeader('X-Powered-By');
    res.removeHeader('Server');
    return res.status(401).json(output);
}

function unauthorizedError(req, res) {
    var output = {
        status: false
        , content: 'دسترسی شما به برنامه غیر فعال شده است لطفا مجدد وارد شوید'
        , title: 'عدم دسترسی'
    }
    logOutput(req, output, "403 unauthorized error")
    res.removeHeader('Transfer-Encoding');
    res.removeHeader('X-Powered-By');
    res.removeHeader('Server');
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
    error200: error200,
    validationError: validationError,
    accessError: accessError,
    unauthorizedError: unauthorizedError,
    invalidUserError: invalidUserError
}










