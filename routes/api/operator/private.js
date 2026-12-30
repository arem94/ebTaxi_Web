const { default: axios } = require('axios');
const express = require('express');
const router = express.Router();
const { body, query, validationResult } = require('express-validator');
const basic = require('../../../config/basic');
const db = require('../../../controller/db/operator');
const { sendMessage } = require('../../../controller/sms');
const voip = require('../../../controller/voip');
const tripInsert = require('../../../controller/db/tripInsert');
const output = require('../../../helper/output');
const outputV2 = require('../../../helper/output-V2');
const { createProxyMiddleware } = require("http-proxy-middleware");
const { validationError } = require('../../../helper/output-V2');
const { cacheMiddleware } = require('../../../config/catchConfig');
const { normalizeAddress, extractUntilFirstNumber } = require('../../../helper/normalizer');
const { addAndProcessTrip, publishTrip, KEY_PHONE, editTripHandler, copyTrip } = require('../../../controller/db/trip');
const { searchAddress } = require('../../../controller/db/address');
const { tripAssignDriver } = require('@/controller/db/panel');
const { hourMin2Date } = require('@/helper/dateHelper');
const { feedbackAdd, feedbackFinished, feedbackUntrack, feedbackFollowup, feedbackDetails, feedbackAccept, getRatingitems } = require('@/controller/db/opTripFeedback');


router.get('/queue/:que', output.accessError,
    output.validationError,
    (req, res) => {
        voip.queueStatus(req.params.que, basic.currentUser.userSip, (result) => {
            output.response(req, res, result)
        }, (err) => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.post('/queue/:que', output.accessError,
    output.validationError,
    async (req, res) => {
        try {

            var mq = await db.getMandatoryQue(basic.currentUser.opCode)
            var mandatoryQue = await mq?.mandatoryQue?.split(',')
            mandatoryQue?.forEach(element => {
                if (element.trim() != '')
                    voip.addToQueue(element, basic.currentUser.userSip, basic.currentUser.opCode, (r) => { }, (err1) => { })
            });
        } catch (e) {
            console.log(e)
        }

        try {
            var uq = await db.getUnauthorizedQue(basic.currentUser.opCode)
            var unauthorizedQue = await uq?.unauthorizedQue?.split(',')
            unauthorizedQue?.forEach(element => {
                if (element.trim() != '')
                    voip.removeFromQueue(element, basic.currentUser.userSip, (r) => { }, (err2) => { })
            });
        } catch (e) {
            console.log(e)
        }

        voip.addToQueue(req.params.que, basic.currentUser.userSip, basic.currentUser.opCode, (result) => {
            output.response(req, res, result)
        }, (err) => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.delete('/queue/:que', output.accessError,
    output.validationError,
    async (req, res) => {


        try {
            var mq = await db.getMandatoryQue(basic.currentUser.opCode)
            var mandatoryQue = await mq?.mandatoryQue?.split(',')

            mandatoryQue?.forEach(element => {
                if (element.trim() != '')
                    voip.removeFromQueue(element, basic.currentUser.userSip, (r) => { }, (err2) => { })
            });
        } catch (e) {
            console.log(e)
        }

        voip.removeFromQueue(req.params.que, basic.currentUser.userSip, (result) => {
            output.response(req, res, result)
        }, (err) => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/caller-id', output.accessError,
    (req, res) => {
        db.getCallerId(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/caller-id/logs', output.accessError,
    (req, res) => {
        db.getCallLogs(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/cust-info', output.accessError,
    (req, res) => {
        db.getCustInfo(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })
router.get('/current-address', output.accessError,
    (req, res) => {
        db.getCurrentAddress(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


// router.get('/current-address/v2', output.accessError,
//     (req, res) => {
//         db.getCurrentAddressV2(req.query, result => {
//             output.response(req, res, result)
//         }, err => {
//             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
//         })
//     })


//deprecat
router.get('/current-dest-address', output.accessError,
    (req, res) => {
        db.getCurrentDestAddress(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })
router.get('/trip/history', output.accessError,
    (req, res) => {
        db.tripSearch(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/trip/not-station', output.accessError,
    (req, res) => {
        db.getTripNotSt(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/trip/not-station/count', output.accessError,
    (req, res) => {
        db.getTripNotStCount(req.query, result => {
            output.response(req, res, result)
        }, err => {
            console.log(err)
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


router.use('/duplicate-address',
    createProxyMiddleware({
        target: "http://localhost:1001",
        changeOrigin: true,
        logLevel: 'debug',
        pathRewrite: { '^/': '/geo/duplicate-address/' },
        on: {
            proxyReq: (proxyReq, req, res) => {

                /* handle proxyReq */
                if (req.body) {
                    // اعمال تغییرات لازم روی body
                    // مثلا اصلاح توکن
                    const bodyData = JSON.stringify(req.body);
                    // حتما header ها رو تنظیم کن
                    proxyReq.setHeader('Content-Type', 'application/json');
                    proxyReq.setHeader('Content-Length', Buffer.byteLength(bodyData));
                    // بدنه اصلاح شده رو بنویس
                    proxyReq.write(bodyData);
                    proxyReq.end();
                }
            },
        }
    })
)

router.get('/trip/voice', output.accessError,
    (req, res) => {
        db.getTripVoice(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

/**deprecate */
router.post('/trip', output.accessError,
    (req, res) => {
        db.insertNewTrip(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.put('/trip/edit',
    body('tripCode').notEmpty().withMessage("کد سفر وارد نشده است"),
    body('custMobile').notEmpty().withMessage("همراه وارد نشده است"),
    body('custName').notEmpty().withMessage("نام وارد نشده است"),
    body('addresses').custom(value => {
        if (value.length < 1) {
            throw new Error('آدرس مبدا یا مقصد وارد نشده است');
        }
        return true;
    }),
    validationError,
    (req, res, next) => {
        var params = { ...req.body, opCode: basic?.currentUser?.opCode }
        req.body = params
        next();
    },
    editTripHandler)


/**deprecate */
router.post('/trip/v3',
    body('tel').notEmpty().withMessage("شماره تماس نمیتواند خالی باشد"),
    body('custName').notEmpty().withMessage("نام مهمان را وارد نمایید"),
    validationError,
    (req, res) => {
        var params = { ...req.body, opCode: basic?.currentUser?.opCode }
        tripInsert.insertTrip(params, result => {
            outputV2.response(req, res, result)
        }, err => {
            outputV2.error(req, res, err, err)
        })
    })


router.post('/trip-available',
    body('custTel').notEmpty().withMessage("شماره تماس نمیتواند خالی باشد"),
    body('custMobile').notEmpty().withMessage("شماره همراه نمیتواند خالی باشد"),
    body('custName').notEmpty().withMessage("نام مهمان را وارد نمایید"),
    body('addresses').custom(value => {
        if (value.length < 1) {
            throw new Error('آدرس مبدا یا مقصد وارد نشده است');
        }
        return true;
    }),
    validationError,
    async (req, res) => {
        var params = { ...req.body, opCode: basic?.currentUser?.opCode, agentType: KEY_PHONE }

        try {
            await addAndProcessTrip(params, (level, result) => {
                console.log("NEW Trip INSERT result level : ", level)
                if (level == 3) {
                    // var availableTariffs = result.availableTariffs.map(item => ({ ...item, priceStr: 'پس کرایه', stepCount: 0 }))
                    // result = { ...result, availableTariffs }
                    outputV2.response(req, res, result)
                }
            })
        } catch (e) {
            outputV2.error(req, res, e.message, e.message)
        }
    })


router.post('/trip-publish',
    body('tripUUID').notEmpty().withMessage("کد سفر نامشخص"),
    body('tariffCode').notEmpty().withMessage("تعرفه انتخاب نشده است"),
    validationError,
    async (req, res) => {
        var params = { ...req.body, opCode: basic?.currentUser?.opCode }
        try {
            var tripUUID = params?.tripUUID
            var tripCount = req?.body?.tripCount;
            var isInPerson = req?.body?.isInPerson ?? 0;
            var publishDesc = ''
            if (tripCount > 1) {
                publishDesc = tripCount + ' سفر همزمان'
            }


            var reserveTime = hourMin2Date(params?.reserveHour, params?.reserveMinute)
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
            outputV2.response(req, res, { status: true, message: 'با موفقیت ثبت گردید' })
        } catch (e) {
            console.log(e)
            outputV2.error(req, res, e.message, e.message)
        }
    })


router.delete('/trip', output.accessError,
    (req, res) => {
        db.cancelTrip(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.post('/trip/follow-up', output.accessError,
    (req, res) => {
        db.tripFollowUp(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })



router.get('/call-result/options',
    (req, res) => {
        db.getCallResutlOptions(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


router.post('/search-address', searchAddress)


router.delete('/cust-address',
    (req, res) => {
        db.archiveCustAddress(req.body, result => {
            outputV2.response(req, res, result)
        }, err => {
            outputV2.error(req, res, err, err)
        })
    })

router.get('/class-city',
    (req, res) => {
        db.getClassCity(req.query, result => {
            outputV2.response(req, res, result)
        }, err => {
            outputV2.error(req, res, err, err)
        })
    })

router.post('/location2Address',
    (req, res) => {
        axios.get(process.env.MICROSERVICE_PATH + ":1001/geo/reverse", {
            params: {
                lat: req?.body?.lat,
                lng: req?.body?.lng,
                type: 'DB'
            }
        }).then(result => {
            outputV2.response(req, res, { address: result.data })
        }).catch(err => {
            outputV2.error(req, res, "err", err)
        })
    })

router.post('/call-result',
    (req, res) => {
        db.setCallResult(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/news', output.accessError,
    (req, res) => {
        db.getNews(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/cities', cacheMiddleware,
    (req, res) => {
        db.getCities(req.query, result => {
            outputV2.response(req, res, result)
        }, err => {
            outputV2.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


router.post('/classes', cacheMiddleware,
    (req, res) => {
        db.getClasses(req.body, result => {
            outputV2.response(req, res, result)
        }, err => {
            outputV2.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/tariff',
    (req, res) => {

        db.getTariff(req.query, result => {
            outputV2.response(req, res, result)
        }, err => {

            console.log(err)
            outputV2.error(req, res, err, err)
        })
    })


router.put('/trip/wrong-st', output.accessError,
    (req, res) => {
        db.setTripWrongStReport(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/station/status', output.accessError,
    (req, res) => {
        db.getStationStatus(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })
router.get('/station/last-trip', output.accessError,
    (req, res) => {
        db.getLastTripStation(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })
router.get('/station/turns', output.accessError,
    (req, res) => {
        db.getStationTurns(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.put('/station/turns', output.accessError,
    (req, res) => {
        db.changeStTurn(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.delete('/station/turns', output.accessError,
    (req, res) => {
        db.removeStTurn(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/addr2st', output.accessError,
    (req, res) => {
        db.addr2st(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/current-mobile', output.accessError,
    (req, res) => {
        db.getCurrentMobile(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/chart', output.accessError,
    (req, res) => {
        db.getChartInfo(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/summery-report', output.accessError,
    (req, res) => {
        db.getSummeryReport(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


router.get('/complaint', output.accessError,
    (req, res) => {
        db.getComplaint(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.post('/complaint', output.accessError,
    (req, res) => {
        db.insertComplaint(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/complaint/types', output.accessError,
    (req, res) => {
        db.getComplaintTypes(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })



function xmlValue(str) {
    if (str === null) {
        return null;
    }

    const pattern = /<.*?>/g;

    if (pattern.test(str)) {
        return str.replace(pattern, '').trim();
    }

    return str;
}

router.get('/driver/time-line',
    (req, res) => {
        db.getReportTimeLine(req.query, result => {
            outputV2.response(req, res, result)
        }, (err) => {
            outputV2.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/driver/lock',
    (req, res) => {
        db.driverLockList(req?.query, result => {
            outputV2.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.post('/driver/lock',
    (req, res) => {
        db.driverLock(req?.body, result => {
            outputV2.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.delete('/driver/lock',
    (req, res) => {
        db.driverUnlock(req?.body, result => {
            outputV2.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/driver',
    (req, res) => {
        db.getDriverInfo(req?.query, result => {
            outputV2.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/driver/turnover',
    (req, res) => {
        db.getDriverTurnOver(req?.query, result => {
            outputV2.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/driver/send-link',
    (req, res) => {
        db.getDriverInfo(req?.query, result => {
            sendMessage(result.driverAppLink, result.driverMobile)
            outputV2.response(req, res, { status: true, msg: "با موفقیت ارسال شد" })
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.post('/driver/suggestion',
    (req, res) => {
        db.addDriverSuggestion(req?.body, result => {
            outputV2.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/support',
    (req, res) => {
        db.supportGet(req?.query, result => {
            outputV2.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/support/v2',
    (req, res) => {
        db.supportGetV2(req?.query, result => {
            outputV2.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })



router.post('/support',
    (req, res) => {
        db.supportAccept(req?.body, result => {
            outputV2.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.put('/support',
    (req, res) => {
        db.addSupportResult(req?.body, result => {
            outputV2.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })
router.post('/support/add',
    (req, res) => {
        db.addSupport(req?.body, result => {
            outputV2.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/driver/report/turn-alarm',
    (req, res) => {
        db.getDriverTurnAlarmReport(req?.query, result => {
            outputV2.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/driver/report/st-reg-out',
    (req, res) => {
        db.getDriverStRegOutReport(req?.query, result => {
            outputV2.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/driver/report/st-reg-in',
    (req, res) => {
        db.getDriverStRegInReport(req?.query, result => {
            outputV2.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


router.get('/trip',
    query('tripCode').notEmpty().withMessage("کد سفر ارسال نشده است"),
    output.validationError,
    (req, res) => {
        db.getTripDetails(req?.query, result => {
            outputV2.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })
router.get('/trip/v3',
    query('tripCode').notEmpty().withMessage("کد سفر ارسال نشده است"),
    output.validationError,
    (req, res) => {
        db.getTripDetailsV2(req?.query, result => {
            outputV2.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })



router.post('/calc-price',
    (req, res) => {
        db.calcPrice(req.body, result => {
            // res.send(result)
            outputV2.response(req, res, result)

            // output.response(req, res, result, result.status)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.post('/car-types',
    (req, res) => {
        tripInsert.getCarTypes(req.body)
        db.calcPrice(req.body, result => {
            // res.send(result)
            outputV2.response(req, res, result)
            // output.response(req, res, result, result.status)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/transactions', output.accessError,
    (req, res) => {
        db.getTransactions(req.query, result => {
            output.response(req, res, result, result.status)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/accessibility', output.accessError,
    (req, res) => {
        db.getOperatorAccessibility(req.query?.tariffCode, req?.query?.classCode, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })












router.delete('/address', output.accessError,
    (req, res) => {
        db.archiveAddress(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })








/**
 * @api post /api/operator/private/trip/feedback
 * @summary افزودن بازخورد  
 * @tag Operator-Private-Feedback
 *
 * @param query ratingItems  string required 
 * @param query description  string required 
 * @param query tripCode int required
 * @param query voiceId  string required
 * @param query callerNumber string required
 * 
 * @param header x-auth-token string required | توکن احراز هویت 
 */
router.post('/trip/feedback', output.accessError,
    async (req, res) => {
        try {
            const params = {
                ...req?.body,
                opCode: basic.currentUser.opCode
            }
            console.log(params)
            const result = await feedbackAdd(params)
            console.log(result)

            outputV2.response(req, res, result)
        } catch (e) {
            outputV2.error(req, res, e.message, e)
        }
    })


/**
 * @api put /api/operator/private/trip/feedback
 * @summary ثبت نتیجه باز خورد 
 * @tag Operator-Private-Feedback
 *
 * @param query ratingItems  int required 
 * @param query actionType  int required 
 * @param query feedbackCode int required
 * @param query description  string required
 * 
 * @param header x-auth-token string required | توکن احراز هویت 
 */
router.put('/trip/feedback', output.accessError,
    async (req, res) => {
        try {
            const params = {
                ...req?.body,
                opCode: basic.currentUser.opCode
            }
            const result = await feedbackFinished(params)
            outputV2.response(req, res, result)
        } catch (e) {
            outputV2.error(req, res, e.message, e)
        }
    })

/**
 * @api get /api/operator/private/trip/feedback
 * @summary دریافت لیست باز خوردها 
 * @tag Operator-Private-Feedback
 * 
 * @param header x-auth-token string required | توکن احراز هویت 
 */
router.get('/trip/feedback', output.accessError,
    async (req, res) => {
        try {
            const params = {
                ...req?.query,
                opCode: basic.currentUser.opCode
            }

            const untrack = await feedbackUntrack(params)
            const followUp = await feedbackFollowup(params)

            console.log(followUp)
            if (params?.type == 0) {
                outputV2.response(req, res, untrack)
            } else {
                outputV2.response(req, res, followUp)
            }
        } catch (e) {
            outputV2.error(req, res, e.message, e)
        }
    })


/**
 * @api get /api/operator/private/trip/feedback
 * @summary دریافت لیست باز خوردها 
 * @tag Operator-Private-Feedback
 * 
 * @param header x-auth-token string required | توکن احراز هویت 
 */
router.get('/trip/feedback/report', output.accessError,
    async (req, res) => {
        try {
            const params = {
                ...req?.query,
                opCode: basic.currentUser.opCode
            }
            const result = await feedbackReports(params)
            outputV2.response(req, res, result)
        } catch (e) {
            outputV2.error(req, res, e.message, e)
        }
    })


/**
 * @api get /api/operator/private/trip/feedback/details/{feedbackCode}
 * @summary دریافت جزییات باز خورد 
 * @tag Operator-Private-Feedback
 * @param path feedbackCode int required | کد بازخورد 
 * @param header x-auth-token string required | توکن احراز هویت 
 */
router.get('/trip/feedback/details/:feedbackCode', output.accessError,
    async (req, res) => {
        try {
            const result = await feedbackDetails(req?.params?.feedbackCode)
            outputV2.response(req, res, result)
        } catch (e) {
            outputV2.error(req, res, e.message, e)
        }
    })


/**
 * @api post /api/operator/private/trip/feedback/accept/{feedbackCode}
 * @summary قبول پیگیری بازخورد 
 * @tag Operator-Private-Feedback
 * @param path feedbackCode int required | کد بازخورد 
 * @param header x-auth-token string required | توکن احراز هویت 
 */
router.post('/trip/feedback/accept/:feedbackCode', output.accessError,
    async (req, res) => {
        try {
            const params = {
                opCode: basic.currentUser.opCode,
                feedbackCode: req?.params?.feedbackCode
            }
            const result = await feedbackAccept(params)
            outputV2.response(req, res, result)
        } catch (e) {
            outputV2.error(req, res, e.message, e)
        }
    })

/**
 * @api get /api/operator/private/trip/feedback/rating-items
 * @summary دریافت لیست گزینه های بازخورد سنجی
 * @tag Operator-Private-Feedback
 * @param query tripCode int required | کد سفر 
 * @param query score int required | امتیاز 
 * @param header x-auth-token string required | توکن احراز هویت 
 */
router.get('/trip/feedback/rating-items', output.accessError,
    async (req, res) => {
        try {
            const params = {
                opCode: basic.currentUser.opCode,
                tripCode: req?.query?.tripCode,
                score: req?.query?.score
            }

            const result = await getRatingitems(params)
            outputV2.response(req, res, result)
        } catch (e) {
            outputV2.error(req, res, e.message, e)
        }
    })












router.get('/station', output.accessError,
    (req, res) => {
        db.getStationDetails(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.post('/station', output.accessError,
    (req, res) => {
        db.add2St(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


module.exports = router;