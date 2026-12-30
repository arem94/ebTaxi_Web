const express = require('express');
const { body, query, validationResult, header } = require('express-validator');

const router = express.Router();
const output = require('../../../helper/output-V2');
const db = require('../../../controller/db/panel');
const authentication = require('../../../helper/authentication');



/**
 * @swagger
 * /api/business/login:
 *   get:
 *     summary: ورود کسب‌وکار
 *     description: ورود با نام کاربری و رمز عبور
 *     tags:
 *       - Business-public
 *
 *     parameters:
 *       - in: query
 *         name: username
 *         required: true
 *         description: نام کاربری
 *         schema:
 *           type: string
 *         example: admin
 *
 *       - in: query
 *         name: password
 *         required: true
 *         description: رمز عبور
 *         schema:
 *           type: string
 *         example: "12345678"
 *
 */
router.get('/login',
    query('username').notEmpty().withMessage("نام کاربری وارد نشده است"),
    query('password').notEmpty().withMessage("کلمه عبور وارد نشده است"),
    output.validationError,
    (req, res) => {
        var params = { ipv4: req.ipv4, userAgent: req.ua.ua, ...req.query }

        var result = {
            userCode: 1,
            userMobile: '',
        }
        // output.response(req, res, result)
        setTokenResponse(req, res, result.userCode, result)
    })


/**
 * @api GET /api/business/verify
 * @summary احراز هویت کاربر
 * @tag Business-public
 *
 * @param query username string required 
 * @param query password string required 
 * @param query verifyCode string required
 * @param query refresh string optional | توکن بلند مدت
 */
router.get('/verify',
    authentication.isTrueSession,
    (req, res, next) => {
        if (!req?.query?.refresh)
            return next()
        setTokenResponse(req, res,
            req.userInfo.moreInfo.userCode,
            req.userInfo.moreInfo
        )
    },
    query('username').notEmpty().withMessage("نام کاربری وارد نشده است"),
    query('password').notEmpty().withMessage("کلمه عبور وارد نشده است"),
    query('verifyCode').notEmpty().withMessage("کد تایید را وارد نمایید"),
    output.validationError,
    (req, res) => {
        var result = {
            userCode: 1,
            firstName: 'امیر',
            lastName: 'عرفانیان',
            mobile: '09156193802'
        }


        db.verify(req.query, moreInfo => {
            setTokenResponse(req, res, moreInfo.userCode, moreInfo)
        }, (err) => {
            output.error(req, res, err)
        })
    })


/**
 * @api GET /api/business/register
 * @summary ثبت نام کاربر
 * @tag Business-public
 *
 * @param query mobile string required 
 * @param query firstName string required 
 * @param query lastName string required
 * @param query tel string optional | تلفن ثابت اختیاری
 * @param query address string required | آدرس پیش فرض مشترک
 * @param query lat decimal required | موقعیت آدرس پیش فرض مشترک
 * @param query lng decimal required | موقعیت آدرس پیش فرض مشترک
 * @param query referrer string optional | شماره همراه معرف کاربر
 */
router.get('/register',
    query('mobile').notEmpty().withMessage("شماره همراه وارد نشده است"),
    query('firstName').notEmpty().withMessage("نام وارد نشده است"),
    query('lastName').notEmpty().withMessage("نام خانوادگی وارد نشده است"),
    query('address').notEmpty().withMessage("آدرس پیش فرض وارد نشده است"),
    query('lat').notEmpty().withMessage("موقعیت آدرس انتخاب نشده است"),
    query('lng').notEmpty().withMessage("موقعیت آدرس انتخاب نشده است"),
    output.validationError,
    (req, res) => {

        var result = {
            status: 1,
            msg: 'با موفقیت ثبت شد',
        }

        // var result = {
        //     status: 0,
        //     msg: 'با این همراه شما اشتراک دارید'
        // }

        output.response(req, res, result)
    })

async function setTokenResponse(req, res, userCode, moreInfo) {
    await authentication.addSession(process.env.PANEL_CONCURRENT_USER, process.env.PANEL_RT_TTL_S, req.ipv4, req.ua, "panel-" + userCode, moreInfo, err => {
        output.error(req, res, 'شرمنده خطای در اعطای دسترسی به شما رخ داده', err)
    }, async rt => {
        var at = await authentication.generateAccessToken(req.ipv4, req.ua, userCode, moreInfo)
        var response = {
            refreshToken: rt,
            accessToken: at,
            ttl: process.env.PANEL_AT_TTL_S
        }
        output.response(req, res, response)
    })
}



module.exports = router;