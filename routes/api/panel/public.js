const express = require('express');
const { body, query, validationResult } = require('express-validator');

const router = express.Router();
const output = require('../../../helper/output-V2');
const db = require('../../../controller/db/panel');
const authentication = require('../../../helper/authentication');
const { userLogin, userVerify, checkUser } = require('@/controller/db/users');
const { sendSmsVerify } = require('@/controller/sms');
const uaParser = require('ua-parser-js');

router.get('/login',
    query('username').notEmpty().withMessage("نام کاربری وارد نشده است"),
    query('password').notEmpty().withMessage("کلمه عبور وارد نشده است"),
    // query('challengeId').notEmpty().withMessage("من ربات نیستم را ضربه بزنید"),

    output.validationError,
    async (req, res) => {
        try {
            var params = { ipv4: req.ipv4, userAgent: req.ua.ua, ...req.query }
            var result = await userLogin(params)
            var status = result.status


            console.log(result)
            switch (status) {
                case -1:
                    output.error(req, res, result.msg, result.msg)
                    break;
                case 1:
                    var moreInfo = JSON.parse(result.moreInfo)
                    setTokenResponse(req, res, moreInfo?.userCode, moreInfo)
                    break;
                case 2:
                    sendSmsVerify(result?.verifyCode, result?.mobile)
                    var response = { twoStepVerify: true, ttl: result.allowReqAfterSec, mobileHashed: result.mobileHashed }
                    output.response(req, res, response)
                    break;
                default:
                    output.error(req, res, 'خطایی تعریف نشده رخ داده است لطفا با پشتیبانی تماس بگیرید', err)
                    break
            }
        } catch (err) {
            console.log(err)
            output.error(req, res, 'خطایی تعریف نشده رخ داده است لطفا با پشتیبانی تماس بگیرید', err)
        }
    })

router.get('/verify',
    authentication.isTrueSession,

    async (req, res, next) => {
        if (!req?.query?.refresh)
            return next()
        var moreInfo = req.userInfo.moreInfo
        const ipv4 = req.headers['x-forwarded-for'] || req.socket.remoteAddress
        const ua = uaParser(req.headers['user-agent']);
        var userCheck = await checkUser(moreInfo.userCode, ipv4, ua)
        if (userCheck?.status == 1) {
            setTokenResponse(req, res,
                moreInfo.userCode,
                moreInfo
            )
        } else {
            output.unauthorizedError(req, res)
        }
    },
    query('username').notEmpty().withMessage("نام کاربری وارد نشده است"),
    query('password').notEmpty().withMessage("کلمه عبور وارد نشده است"),
    query('verifyCode').notEmpty().withMessage("کد تایید را وارد نمایید"),
    output.validationError,
    async (req, res) => {
        try {
            const result = await userVerify(req.query)
            console.log(result)
            if (result?.status == 1) {
                const moreInfo = JSON.parse(result.moreInfo)
                setTokenResponse(req, res, moreInfo.userCode, moreInfo)
            } else {
                output.error(req, res, result?.msg, result)
            }
        } catch (err) {
            console.log(err)
            output.error(req, res, err)
        }
        // db.verify(req.query, moreInfo => {
        //     setTokenResponse(req, res, moreInfo.userCode, moreInfo)
        // }, (err) => {
        //     output.error(req, res, err)
        // })
    })

async function setTokenResponse(req, res, userCode, moreInfo) {

    await authentication.addSession(process.env.PANEL_CONCURRENT_USER, process.env.PANEL_RT_TTL_S, req.ipv4, req.ua, "panel-" + userCode, moreInfo, err => {
        output.error(req, res, 'شرمنده خطای در اعطای دسترسی به شما رخ داده', err)
    }, async rt => {
        var at = await authentication.generateAccessToken(req.ipv4, req.ua, userCode, moreInfo)

        var response = {
            refreshToken: rt,
            isPasswordExpire: moreInfo.isPasswordExpire,
            accessToken: at,
            ttl: process.env.PANEL_AT_TTL_S
        }
        output.response(req, res, response)
    })
}



module.exports = router;