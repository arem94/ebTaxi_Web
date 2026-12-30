const express = require('express');
const Validation = require('../../../helper/validation')
const { body, query, validationResult } = require('express-validator');

const router = express.Router();
const output = require('../../../helper/output-V2');
const operatorDB = require('../../../controller/db/operator')
const axios = require('axios');
const sms = require('../../../controller/sms');
const sendDriverMessage = require('../../../socketIO/sendDriverMessage');
const sendCustomerMessage = require('../../../socketIO/sendCustomerMessage');
const { insertTrip } = require('../../../controller/db/tripInsert');

router.use('/', (req, res, next) => {
    req.query = {
        ...req.query,
        period: req.headers['x-period']
    }

    req.body = {
        ...req.body,
        ...req.query,
        period: req.headers['x-period']
    }
    next()
})


router.get('/trip/details',
    output.validationError,
    (req, res) => {
        operatorDB.getTripDetails(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.post('/calc-price',
    output.validationError,
    (req, res) => {
        operatorDB.calcPrice(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.post('/push/driver',
    (req, res) => {
        sendDriverMessage(req?.body?.receiver, req?.body?.msgText, req?.body?.msgId);
        output.response(req, res, { status: true })
    })
router.post('/push/customer',
    (req, res) => {
        sendCustomerMessage(req?.body?.receiver, req?.body?.msgText, req?.body?.msgId);
        output.response(req, res, { status: true })

    })

router.post('/driver/station-io',
    (req, res) => {

        sendCustomerMessage(req?.body?.receiver, req?.body?.msgText, req?.body?.msgId);
        output.response(req, res, { status: true })
    })

router.post('/driver/trip/finished',
    (req, res) => {
        sendCustomerMessage(req?.body?.receiver, req?.body?.msgText, req?.body?.msgId);
        output.response(req, res, { status: true })
    })


router.post('/trip',
    // body('mobile').notEmpty().withMessage("شماره همراه نمیتواند خالی باشد"),
    body('tel').notEmpty().withMessage("شماره تماس نمیتواند خالی باشد"),
    body('custName').notEmpty().withMessage("نام مهمان را وارد نمایید"),
    output.validationError,
    (req, res) => {
        var params = { ...req.body, opCode: req.body?.opCode }
        insertTrip(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, err, err)
        })
    })


const { addAndProcessTrip, publishTrip, KEY_PHONE, editTripHandler, copyTrip } = require('../../../controller/db/trip');
const { hourMin2Date } = require('@/helper/dateHelper');
const { tripAssignDriver, tripSearch, tripDetails } = require('@/controller/db/panel');



router.post('/trip-available',
    body('custTel').notEmpty().withMessage("شماره تماس نمیتواند خالی باشد"),
    body('custMobile').notEmpty().withMessage("شماره همراه نمیتواند خالی باشد"),
    body('custName').notEmpty().withMessage("نام مهمان را وارد نمایید"),
    body('opCode').notEmpty().withMessage("کد اپراتور الزامی است"),
    body('addresses').custom(value => {
        if (value.length < 1) {
            throw new Error('آدرس مبدا یا مقصد وارد نشده است');
        }
        return true;
    }),
    output.validationError,
    async (req, res) => {
        var params = { ...req.body, opCode: req.body?.opCode, agentType: KEY_PHONE }

        try {
            await addAndProcessTrip(params, (level, result) => {
                console.log("NEW Trip INSERT result level : ", level)
                if (level == 3) {
                    // var availableTariffs = result.availableTariffs.map(item => ({ ...item, priceStr: 'پس کرایه', stepCount: 0 }))
                    // result = { ...result, availableTariffs }
                    output.response(req, res, result)
                }
            })
        } catch (e) {
            output.error(req, res, e.message, e.message)
        }
    })

router.post('/trip-publish',
    body('tripUUID').notEmpty().withMessage("کد سفر نامشخص"),
    body('tariffCode').notEmpty().withMessage("تعرفه انتخاب نشده است"),
    body('opCode').notEmpty().withMessage("کد اپراتور الزامی است"),
    output.validationError,
    async (req, res) => {
        var params = { ...req.body }
        try {
            var tripUUID = params?.tripUUID
            var tripCount = params?.tripCount;
            var isInPerson = params?.isInPerson;
            var publishDesc = ''
            if (tripCount > 1) {
                publishDesc = tripCount + ' سفر همزمان'
            }
            var reserveTime = await hourMin2Date(params?.reserveHour, params?.reserveMinute)
            if (params?.reserveHour < 0) {
                reserveTime = undefined
            }
            var trip = await publishTrip(tripUUID, params?.tariffCode, params?.targetDriverCode, publishDesc, reserveTime, isInPerson)
            if (params?.targetDriverCode ?? 0 > 0) {
                var params = {
                    driverCode: params?.targetDriverCode,
                    tripCode: trip?.tripCode,
                    _userCode: isInPerson == 1 ? 0 : (trip?.opCode ?? 0)
                }

                tripAssignDriver(params, callback => { }, error => { })
            }
            for (var i = 1; i < tripCount; i++) {
                tripUUID = await copyTrip(tripUUID)
            }
            output.response(req, res, { status: true, message: 'با موفقیت ثبت گردید' })
        } catch (e) {
            console.log(e)
            output.error(req, res, e.message, e.message)
        }
    })


router.get('/accessibility',
    (req, res) => {
        operatorDB.getOperatorAccessibility(req.query?.tariffCode, req?.query?.classCode, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


/**
* @api GET /internal/api/trip
* @summary جستجوی سفرها
* @tag Internal
*
* @param query mobile decimal optional | همراه مهمان | example = توضیحات
* @param query custName decimal optional | جستجوی ترکیبی | example = توضیحات
* @param query driverCode decimal optional | کد راننده | example = توضیحات
* @param query smartCode decimal optional | کد هوشمند | example = توضیحات
* @param query oStCode decimal optional | کد ایستگاه مبدا | example = توضیحات
* @param query tripCode decimal optional | کد سفر | example = توضیحات
* @param query offset decimal optional | شماره صفحه | example = توضیحات
* @param query pageSize decimal optional | تعداد ایتم در هر صفحه | example = توضیحات
* @param query fromDate decimal optional | از تاریخ | example = توضیحات
* @param query toDate decimal optional | تا تاریخ | example = توضیحات
*/
router.get('/trip',
    async (req, res) => {
        if (req.body.offset == -1) {
            output.excelResponsePaged(req, res, req.body, tripSearch)
        } else {
            var pageSize = 100
            var offset = req.body?.offset / pageSize;
            var v1 = req.body?.offset % pageSize;
            if (v1 > 0)
                offset = offset + 1
            var result = await tripSearch(offset, pageSize, false, req.body)
            output.response(req, res, result)
        }
    })



router.get('/trip/details',
    (req, res) => {
        tripDetails(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })

/**
* @api GET /internal/api/cust-info
* @summary جستجوی مشخصات مهمان
* @tag Internal
*
* @param query mobile decimal requierd | همراه مهمان | example = توضیحات
*/
router.get('/cust-info',
    (req, res) => {
        output.response(req, res, {})

    })



router.get('/cities', (req, res) => {
    operatorDB.getCities(req.query, result => {
        output.response(req, res, result)
    }, err => {
        output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
    })
})

router.post('/classes', (req, res) => {
    operatorDB.getClasses(req.body, result => {
        output.response(req, res, result)
    }, err => {
        output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
    })
})

router.get('/tariff',
    (req, res) => {

        console.log(req.query)
        operatorDB.getTariff(req.query, result => {
            output.response(req, res, result)
        }, err => {
            console.log(err)
            output.error(req, res, err, err)
        })
    })

module.exports = router;