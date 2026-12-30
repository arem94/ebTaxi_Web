const express = require('express');
const router = express.Router();
const { body, query, validationResult, header } = require('express-validator');
const Validation = require('../../../helper/validation');
const db = require('../../../controller/db/panel')
const output = require('../../../helper/output-V2');
const geography = require('../../../controller/geography');
const coreDB = require('../../../controller/db/core');
const driverDB = require('../../../controller/db/driversV3');
const voipDB = require('../../../controller/db/voip');
const { default: axios } = require('axios');
const log = require('../../../helper/log');
const { yyyymmdd, hhmmss, yyyymmddhhmm } = require('../../../helper/dateHelper');

router.use('/',
    header('x-auth-token').notEmpty().withMessage("توکن احراز هویت ارسال نشده است"),
    output.validationError,
    (req, res, next) => {
        req.body = {
            ...req.body,
            ...req.query,
            _userCode: req.userInfo.moreInfo.userCode,
            _mobile: req.userInfo.moreInfo.mobile,
            _period: req.headers['x-period']
        }
        next()
    })


/**
 * @api GET /api/business/private/basic-info
 * @summary دریافت اطلاعات اولیه
 * @tag Business-private
 * @description پس از احراز هویت و انتقال به داشبورد اصلی در بدو ورود باید فراخوانی و اطلاعات پایه ذخیره شود 
 * @description در صورت داشتن مقدار defaultOrigin باید مقدار مبدا به صورت خودکار پر شود
 * @description در صورت داشتن مقدار messages باید در بدو ورود به صورت پاپ اپ نمایش داده شود
 * @description در صورت داشتن مقدار defaultVehicleType نوع وسیله انتخابی به صورت پیش فرض قرار میگیرد
 * 
 *
 * @param header x-auth-token string required | توکن احراز هویت 
 */
router.get('/basic-info',
    (req, res) => {
        output.response(req, res, {
            firstName: 'امیررضت'
            , lastName: 'عرفانیان'
            , balanceStr: '25,000 تومان'
            , defaultOrigin: { fullAddress: 'سیدرضی 55', lat: 36.39, lng: 59.56, mobile: '09156193802' }
            , defaultVehicleType: { vehicleCode: 1, vehicleImage: 'https://test.ir/image.png', vehicleTitle: 'موتور', vehicleDesc: 'سریع مطمئن' }
            , messages: [{ title: 'test', content: 'test', referrerUrl: '' }]
        })
        // db.getBasicInfo(req.query, result => {
        //     output.response(req, res, result)
        // }, (err) => {
        //     output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        // })
    })



/**
 * @api GET /api/business/private/vehicles
 * @summary دریافت انواع وسیله نقلیه
 * @description پس از انتخاب مبدا 
 * @tag Business-private
 *
 * @param query lat decimal required | موقعیت مبدا | example = توضیحات
 * @param query lng decimal required | موقعیت مبدا | example = توضیحات
 * @param header x-auth-token string required | توکن احراز هویت 
 */
router.get('/vehicles',
    query('lat').notEmpty().withMessage("موقعیت آدرس انتخاب نشده است"),
    query('lng').notEmpty().withMessage("موقعیت آدرس انتخاب نشده است"),
    output.validationError,
    (req, res) => {
        output.response(req, res, {
            vehicles: [
                { vehicleCode: 1, vehicleImage: 'https://test.ir/image.png', vehicleTitle: 'موتور', vehicleDesc: 'سریع مطمئن' },
                { vehicleCode: 1, vehicleImage: 'https://test.ir/image.png', vehicleTitle: 'موتور', vehicleDesc: 'سریع مطمئن' }
            ]
        })
        // db.getBasicInfo(req.query, result => {
        //     output.response(req, res, result)
        // }, (err) => {
        //     output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        // })
    })



/**
 * @api GET /api/business/private/accessiblites
 * @summary دریافت انواع ویژگی ها سفر
 * @tag Business-private
 *
 * @param query lat decimal required | موقعیت مبدا | example = توضیحات
 * @param query lng decimal required | موقعیت مبدا | example = توضیحات
 * @param header x-auth-token string required | توکن احراز هویت 
 */
router.get('/accessiblites',
    query('lat').notEmpty().withMessage("موقعیت آدرس انتخاب نشده است"),
    query('lng').notEmpty().withMessage("موقعیت آدرس انتخاب نشده است"),
    output.validationError,
    (req, res) => {
        output.response(req, res, {
            vehicles: [
                { id: 1, title: 'سریع مطمئن', description: 'سریع مطمئن' },
                { id: 1, title: 'سریع مطمئن', description: 'سریع مطمئن' }
            ]
        })
        // db.getBasicInfo(req.query, result => {
        //     output.response(req, res, result)
        // }, (err) => {
        //     output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        // })
    })



/**
 * @api GET /api/business/private/cargo-values
 * @summary دریافت لیست ارزش کالا
 * @tag Business-private
 *
 * @param query lat decimal required | location
 * @param query lng decimal required | location
 * @param header x-auth-token string required | توکن احراز هویت 
 */
router.get('/cargo-values',
    query('lat').notEmpty().withMessage("موقعیت آدرس انتخاب نشده است"),
    query('lng').notEmpty().withMessage("موقعیت آدرس انتخاب نشده است"),
    output.validationError,
    (req, res) => {
        output.response(req, res, {
            values: [
                { value: 100000, title: 'سریع مطمئن' },
                { value: 1000000, title: 'سریع مطمئن' }
            ]
        })
        // db.getBasicInfo(req.query, result => {
        //     output.response(req, res, result)
        // }, (err) => {
        //     output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        // })
    })


/**
 * @api GET /api/business/private/offers
 * @summary دریافت لیست تخفیفات
 * @tag Business-private
 *
 * @param header x-auth-token string required | توکن احراز هویت 
 */
router.get('/offers',
    query('lat').notEmpty().withMessage("موقعیت آدرس انتخاب نشده است"),
    query('lng').notEmpty().withMessage("موقعیت آدرس انتخاب نشده است"),
    query('vehicleCode').notEmpty().withMessage("موقعیت آدرس انتخاب نشده است"),
    output.validationError,
    (req, res) => {
        output.response(req, res, {
            offers: [

            ]
        })
        // db.getBasicInfo(req.query, result => {
        //     output.response(req, res, result)
        // }, (err) => {
        //     output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        // })
    })


/**
 * @api post /api/business/private/offers
 * @summary بررسی کد تخفیف
 * @tag Business-private
 *
 * @param header x-auth-token string required | توکن احراز هویت 
 */
router.post('/offers',
    output.validationError,
    (req, res) => {
        output.response(req, res, {
            offers: [

            ]
        })
        // db.getBasicInfo(req.query, result => {
        //     output.response(req, res, result)
        // }, (err) => {
        //     output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        // })
    })


























router.get('/cities',
    (req, res) => {
        output.response(req, res, [{ cityName: 'ahsfasf', cityCode: 22 }])
    })



/**
 * @api POST /api/business/private/available-trip
 * @summary ثبت اولیه سرویس 
 * @tag Business-private
 *
 * @param query permanentDesc string optional |
 * @param query desc string optional | توضیحات اختیاری | example = توضیحات
 * @param query stopTimeSec int optional | مدت توقف به ثانیه
 * @param query accessibilities string optional | ویژگی های سفر با استفاده از کاما | example = 1,2,3
 * @param query fareExtra string optional | توکن بلند مدت
 * @param query addresses array required | لیست ادرس ها  | example = {fullAddress,findAddress,lat,lng,cityCode ,cityName}
 */
router.post('/available-trip',
    (req, res) => {

        db.getBasicInfo(req.query, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


/**
 * @api POST /api/business/private/publish-trip
 * @summary ثبت نهایی سفر سرویس 
 * @tag Business-private
 *
 * @param query permanentDesc string optional |
 * @param query desc string optional | توضیحات اختیاری | example = توضیحات
 * @param query stopTimeSec int optional | مدت توقف به ثانیه
 * @param query accessibilities string optional | ویژگی های سفر با استفاده از کاما | example = 1,2,3
 * @param query fareExtra string optional | توکن بلند مدت
 * @param query addresses array required | لیست ادرس ها  | example = {fullAddress,findAddress,lat,lng,cityCode ,cityName}
 */
router.post('/publish-trip',
    (req, res) => {

        db.getBasicInfo(req.query, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


/**
 * @api GET /api/business/private/trip
 * @summary لیست سرویس ها 
 * @tag Business-private
 *
 * @param query permanentDesc string optional |
 * @param query desc string optional | توضیحات اختیاری | example = توضیحات
 * @param query stopTimeSec int optional | مدت توقف به ثانیه
 * @param query accessibilities string optional | ویژگی های سفر با استفاده از کاما | example = 1,2,3
 * @param query fareExtra string optional | توکن بلند مدت
 * @param query addresses array required | لیست ادرس ها  | example = {fullAddress,findAddress,lat,lng,cityCode ,cityName}
 */
router.get('/trips',
    (req, res) => {

        db.getBasicInfo(req.query, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


/**
 * @api DELETE /api/business/private/trip
 * @summary لغو سرویس 
 * @tag Business-private
 *
 * @param query permanentDesc string optional |
 * @param query desc string optional | توضیحات اختیاری | example = توضیحات
 * @param query stopTimeSec int optional | مدت توقف به ثانیه
 * @param query accessibilities string optional | ویژگی های سفر با استفاده از کاما | example = 1,2,3
 * @param query fareExtra string optional | توکن بلند مدت
 * @param query addresses array required | لیست ادرس ها  | example = {fullAddress,findAddress,lat,lng,cityCode ,cityName}
 */
router.get('/trips',
    (req, res) => {

        db.getBasicInfo(req.query, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })




/**
 * @api GET /api/business/private/serach-address
 * @summary جستجوی آدرس 
 * @tag Business-private
 *
 * @param query addresses array required | لیست ادرس ها  | example = {fullAddress,findAddress,lat,lng,cityCode ,cityName}
 */
router.get('/serach-address',
    (req, res) => {

        db.getBasicInfo(req.query, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })





/**
 * @api GET /api/business/private/loc2addr
 * @summary تبدیل موقعیت مکانی به آدرس 
 * @tag Business-private
 *
 * @param query addresses array required | لیست ادرس ها  | example = {fullAddress,findAddress,lat,lng,cityCode ,cityName}
 */
router.get('/loc2addr',
    (req, res) => {

        db.getBasicInfo(req.query, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })



/**
 * @api GET /api/business/private/frequently-address
 * @summary لیست آدرس های پر تکرار 
 * @tag Business-private
 *
 * @param query addresses array required | لیست ادرس ها  | example = {fullAddress,findAddress,lat,lng,cityCode ,cityName}
 */
router.get('/frequently-address',
    (req, res) => {

        db.getBasicInfo(req.query, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


/**
 * @api GET /api/business/private/fast-request
 * @summary لیست درخواست های سریع
 * @tag Business-private
 *
 * @param query addresses array required | لیست ادرس ها  | example = {fullAddress,findAddress,lat,lng,cityCode ,cityName}
 */
router.get('/fast-request',
    (req, res) => {

        db.getBasicInfo(req.query, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


module.exports = router;