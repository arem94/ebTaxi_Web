const express = require('express');
const Validation = require('../../../helper/validation')
const { body, query, validationResult } = require('express-validator');

const router = express.Router();
const output = require('../../../helper/output');
const db = require('../../../controller/db/operator')
const axios = require('axios');
const sms = require('../../../controller/sms');

router.get('/check-app', output.accessError,
    query('appVersion').notEmpty().withMessage("نسخه برنامه وارد نشده است"),
    query('osVersion').notEmpty().withMessage("نسخه سیستم عامل وارد نشده است"),
    query('osType').notEmpty().withMessage("نوع سیستم عامل وارد نشده است"),
    output.validationError,
    (req, res) => {
        db.checkApp(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


router.get('/check-user', output.accessError,
    query('userCode').notEmpty().withMessage("کد کاربر وارد نشده است"),
    query('deviceId').notEmpty().withMessage("شناسه دستگاه وجود ندارد"),
    query('phoneNumber').notEmpty().withMessage("شماره همراه وارد نشده است"),
    output.validationError,
    (req, res) => {
        db.checkUser(req.query, result => {
            setTokenResponse(req, res, req.query.userCode, req.query.phoneNumber, req.query.deviceId, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


router.get('/login', output.accessError,
    query('username').notEmpty().withMessage("نام کاربری خود را وارد نمایید"),
    query('password').notEmpty().withMessage("کلمه عبور خود را وارد نمایید"),
    output.validationError,
    (req, res) => {
        db.login(req.query, result => {
            // sms.sendSmsVerify(result.verifyCode, result.phoneNumber)
            // output.response(req,res, { status: true })
            if (result?.status == 0) {
                output.response(req, res, result?.msg, false)
            } else if (result.userCode)
                setTokenResponse(req, res,
                    result.userCode,
                    result.userSip,
                    req.query.deviceId,
                    result)
            else {
                output.response(req, res, "نام کاربری یا کلمه عبور اشتباه است", false)
            }

        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/verify', output.accessError,
    query('phoneNumber').notEmpty().withMessage(" شماره همراه وارد نشده است"),
    query('verifyCode').notEmpty().withMessage("کد تایید وارد نشده است"),
    query('deviceId').notEmpty().withMessage("شناسه دستگاه وارد نشده است"),
    output.validationError,
    (req, res) => {
        db.verifyCode(req.query, result => {
            setTokenResponse(req, res, result.custCode, result.userSip, req.body.deviceId, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.post('/crash-report',
    (req, res) => {
        db.crashReport(req.body, result => {
            output.response(req, res, "", true)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


function setTokenResponse(req, res, opCode, userSip, deviceId, result, req) {

    Validation.genrateToken({
        opCode: opCode,
        userSip: userSip,
        deviceId: deviceId
    }, '24h', token => {
        var response = {
            ...result,
            token: token
        }
        output.response(req, res, response, result.status)
    }, err => {
        output.error(res, 'شرمنده خطای در اعطای دسترسی به شما رخ داده', err, null)
    })
}

module.exports = router;