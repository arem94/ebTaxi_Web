const express = require('express');
const router = express.Router();
const { body, query, validationResult } = require('express-validator');
const db = require('../../../controller/db/driversV3');
const coreDB = require('../../../controller/db/core');
const sms = require('../../../controller/sms');
const output = require('../../../helper/output-V2');
const { encryptText } = require('../../../helper/authentication/encrypt');
const outputV2 = require('../../../helper/output-V2');

/**
 * @swagger
 * /api/busines/login:
 *   get:
 *     summary: تست ارتباط با سرور
 *     tags:
 *       - Test
 *     responses:
 *       200:
 *         description: ارتباط موفق
 */
router.get('/basic-info',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.getBasicInfo(params, result => {
            if (result) {
                output.response(req, res, result)
            } else {
                output.accessError(req, res, null)
            }
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.put('/system',
    body('status').notEmpty().withMessage("وضعیت مشخص نشده است"),
    output.validationError,
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }

        db.systemIO(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.put('/station',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.stationIO(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


router.post('/sync',
    body('lat').notEmpty().withMessage("موقعیت مکانی ارسال نشده است"),
    body('lng').notEmpty().withMessage("موقعیت مکانی ارسال نشده است"),
    output.validationError,
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.sync(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/def-msg',
    (req, res) => {
        db.getDefMsgs(result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })

    })

router.get('/station',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.getStation(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/station/area',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.getStationPolygon(params.stCode, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/report/summary',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.getReportSummary(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/station/turns',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.getStationTurns(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/station/trips',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.stationTrips(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/trip/manage',
    (req, res) => {
        db.getTripManage(req.userInfo.moreInfo, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/trip/current',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.getCurrentTrips(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/trip/available',
    (req, res) => {
        db.getTripAvailable(req.userInfo.moreInfo, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.post('/trip/price-review',
    (req, res) => {
        var params = {
            ...req.body,
            ...req.userInfo.moreInfo
        }
        db.tripPriceReview(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/trip/accept',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.tripAccept(params, result => {
            if (result.status == 0) {
                output.response(req, res, result)
            } else {
                output.responseFailed(req, res, "شرمنده", result.msg)
            }
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/trip/duration',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.tripDuration(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.post('/trip/wrong-st',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.setWrongStCode(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/trip/cancel-types',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.getCancelTypes(params, result => {
            if (result.status == 0) {
                output.response(req, res, result)
            } else {
                output.responseFailed(req, res, "شرمنده", result.msg)
            }
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/chat',
    (req, res) => {
        coreDB.getMessagesRoom(req.query.roomCode, req.userInfo.moreInfo.driverCode, 'driver', undefined, result => {
            output.response(req, res, result)
        }, (err) => {

            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })

    })


router.post('/chat',
    (req, res) => {
        coreDB.sendMessage2Room(req.body.roomCode, req.userInfo.moreInfo.driverCode, req.body.msg, 'driver', result => {
            output.response(req, res, result)
        }, (err) => {

            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


/**
 * @api PUT /api/driver/v3/private/trip/seen
 * @summary متوجه سفر شدم
 * @description پس از دریافت سفر جهت دریافت پیامک اطلاع رسانی به مشتری انجام میگردد
 * @tag Driver-Private
 * 
 * @param query tripCode int required 
 * @param header x-auth-token string required 
 */
router.put('/trip/seen',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.setSeenTrip(params, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })

    })


/**
 * @api PUT /api/driver/v3/private/trip/arrived
 * @summary رسیدن به مسافر سفر شدم
 * @description پس از رسیدن به مسافر 
 * @tag Driver-Private
 * 
 * @param query tripCode int required 
 * @param header x-auth-token string required 
 */
router.put('/trip/arrived',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.setArrived(params, result => {
            output.response(req, res, result)
        }, (err, fullErr) => {
            output.error(req, res, err, fullErr)
        })
    })


router.put('/trip/pug',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.setPickUpGuest(params, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/taxi-meter/start',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.taxiMeterStart(params, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.post('/taxi-meter/end',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            trips: req.body
        }

        db.taxiMeterEnd(params, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.post('/taxi-meter/cancel',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            trips: req.body
        }

        db.taxiMeterCancel(params, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/taxi-meter/tariff',
    (req, res) => {

        db.getTaxiMeterTariff(req.userInfo.moreInfo, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/taxi-meter/history',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }

        db.getTaxiMeterHistory(params, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/news',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.getNews(params, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/trip/history',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.getTripHistory(params, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/trip/direct-payment/transactions',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.getDirectPaymentHistory(params, result => {
            output.response(req, res, result, result.status)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.post('/trip/end',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.tripSetFinished(params, result => {
            if (result.status >= 0)
                output.response(req, res, result)
            else
                output.responseFailed(req, res, "خطای ثبت مبلغ", result?.msg)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.post('/trip/end-v2',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.tripFinished(params, result => {
            if (result.status >= 0)
                output.response(req, res, result)
            else
                output.responseFailed(req, res, "خطای ثبت مبلغ", result?.msg)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.post('/trip/score',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.setTripScore(params, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/trip/score',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.getScoreReason(params, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/shortcuts',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.getShortcutApps(params,
            result => {
                output.response(req, res, result)
            }, (err) => {
                output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
            })
    })

router.get('/trip/cancel-reason',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.getTripCancelReason(params, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/contacts',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.getContacts(params, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.delete('/trip',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.cancelTrip(params, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/support',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.addSupportReq(params, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.post('/sos',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.requestSOS(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })

    })

router.get('/final-price',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.getFinalPrice(params, result => {
            output.response(req, res, result)
        }, (err, fullError) => {
            output.error(req, res, err, fullError)
        })
    })


router.get('/financial',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.getFinancialInfo(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


router.post('/payment/card2card',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.addCard2Card(params, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/in-person',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.getInPersonInfo(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.post('/in-person',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.insertInPersonTrip(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.post('/auto-accept',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.changeAutoAcceptStatus(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


router.put('/iban',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.updateIBAN(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


router.get('/performance', (req, res) => {
    var params = {
        ...req.userInfo.moreInfo,
        ...req.query
    }
    db.getDriverPerformance(params, result => {
        const { redirectUrl, ...rest } = result;
        const usp = new URLSearchParams(rest);
        const fullUrl = `${redirectUrl}?${usp}`;
        output.response(req, res, fullUrl)
    }, err => {
        output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
    })
})
router.get('/feedback', (req, res) => {
    var params = {
        ...req.userInfo.moreInfo,
        ...req.query
    }
    db.getDriverFeedback(params, result => {
        const { redirectUrl, ...rest } = result;
        const usp = new URLSearchParams(rest);
        const fullUrl = `${redirectUrl}?${usp}`;
        output.response(req, res, fullUrl)
    }, err => {
        output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
    })
})


router.get('/accessibility',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.getDriverAccessibility(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


router.put('/accessibility',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.updateAccessibility(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.put('/profile/mobile',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.verifyDrvMobile(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.put('/profile/birthday',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.body
        }
        db.editDrvBirthday(params, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


router.get('/profile/mobile',
    (req, res) => {
        var params = {
            ...req.userInfo.moreInfo,
            ...req.query
        }
        db.editDrvMobile(params, result => {

            switch (result.status) {
                case 1:
                    sms.sendSmsVerify(result?.verifyCode, result?.phoneNumber, process.env.AUTO_SMS_READ_HASHCODE_DRIVER)
                    output.response(
                        req,
                        res,
                        {
                            twoStepVerify: true,
                            hashedPhone: result?.phoneNumberHashed,
                            ttl: result?.allowReqAfterSec
                        },
                        true)
                    break;
                //پیامک به تازگی صادر و ارسال شده است
                case -1:
                    output.error(req, res, 'خطا', result?.msg)
                    break;
            }
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

module.exports = router;