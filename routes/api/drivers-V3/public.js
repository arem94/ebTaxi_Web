const express = require('express');
const Validation = require('../../../helper/validation')
const { body, query, validationResult } = require('express-validator');

const router = express.Router();
const output = require('../../../helper/output-V2');
const db = require('../../../controller/db/driversV3')
const axios = require('axios');
const sms = require('../../../controller/sms');
const basic = require('../../../config/basic');
const authentication = require('../../../helper/authentication');
const SepPayment = require('../../../controller/SepPayment');
const SepPaymentPG = require('../../../controller/SepPaymentPG');
const SepPaymentPG_NEO = require('../../../controller/SepPaymentPG_NEO');
const { getDriverViolators } = require('@/controller/db/drivers');
const { cacheMiddleware } = require('@/config/catchConfig');

router.get('/check-app',
    query('appVersion').notEmpty().withMessage("نسخه برنامه وارد نشده است"),
    query('osVersion').notEmpty().withMessage("نسخه سیستم عامل وارد نشده است"),
    query('osType').notEmpty().withMessage("نوع سیستم عامل وارد نشده است"),
    output.validationError,
    (req, res, next) => {
        db.checkApp(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.use('/crash-report',
    (req, res, next) => {
        db.crashReport(req.body, result => {
            output.response(req, res, "", true)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })

    })
router.post('/iban',
    (req, res, next) => {
        db.updateIBANRequest(req.body, result => {
            output.response(req, res, result, true)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.put('/iban',
    (req, res, next) => {
        db.updateIBANVerify(req.body, result => {
            output.response(req, res, result, true)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/violators', 
    async (req, res, next) => {
        const result = await getDriverViolators()

        console.log(result)
        output.response(req, res, result, true)

    })


router.post('/temprary-leave',
    (req, res, next) => {

        // res.send({status:true,msg:"sasfasf"})
        db.addDriverLeave(req.body, result => {
            if (result?.status == 1) {
                output.response(req, res, result, true)
            } else {
                output.error(req, res, result.msg, result)
            }
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })

    })

var login = (req, res) => {

    db.login(req.query, result => {
        switch (result.status) {
            case 2:
                setTokenResponse(req, res, result.driverCode, result)
                break;
            //کد تایید ارسال شد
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
            //کاربر اشتباه است
            case 0:

                if (process.env.MCS_SERVER_ADDRESS == '') {
                    output.responseFailed(req, res, 'خطا', "این کد ملی در سامانه موجود نمیباشد")
                } else {
                    var url = process.env.MCS_SERVER_ADDRESS + '/mcs/api/update-driver/' + req?.query?.nationalCode
                    axios.get(url).then(data => {
                        // login(req, res)
                        output.responseFailed(req, res, 'موفق', 'کد ملی شما در سامانه جامع یافت و با موفقیت اطلاعات دریافت شد لطفا جهت ورود مجدد تلاش فرمایید ')
                    }).catch(err => {
                        if (err?.response?.status == 405) {
                            var data = err?.response?.data;
                            output.responseFailed(req, res, data?.title, data?.message)
                        } else {
                            output.responseFailed(req, res, 'خطا', "خطا در دریافت اطلاعات از سامانه جامع")
                        }
                    });
                }

                break;
            //پیامک به تازگی صادر و ارسال شده است
            case -1:
                output.responseFailed(req, res, 'خطا', result?.msg)
                break;

        }
    }, err => {
        output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
    })
}

router.get('/login', login)

router.get('/verify',
    authentication.isTrueSession,
    (req, res, next) => {
        if (!req?.query?.refresh)
            return next()
        setTokenResponse(req, res,
            req.userInfo.moreInfo.driverCode,
            req.userInfo.moreInfo
        )
    },
    query('nationalCode').notEmpty().withMessage("کد ملی خود را وارد نمایید"),
    query('verifyCode').notEmpty().withMessage("کد تایید وارد نشده است"),
    query('deviceId').notEmpty().withMessage("شناسه دستگاه وارد نشده است"),
    output.validationError,
    (req, res, next) => {
        db.verify(req.query, result => {
            if (result.status == 1) {
                result = {
                    ...result,
                    deviceId: req.query.deviceId,
                    mobile: result.mobile
                }
                setTokenResponse(req, res, result.driverCode, result)
            }
            else
                output.responseFailed(req, res, "عدم تطابق", result.msg);
        }, (errStr, err) => {
            output.error(req, res, errStr, err)
        })
    })

async function setTokenResponse(req, res, driverCode, moreInfo) {
    await authentication.addSession(process.env.DRIVER_CONCURRENT_USER, process.env.DRIVER_RT_TTL_S, req.ipv4, req.ua, "driver-" + driverCode, moreInfo, err => {
        output.error(req, res, 'شرمنده خطای در اعطای دسترسی به شما رخ داده', err)
    }, async rt => {
        var at = await authentication.generateAccessToken(req.ipv4, req.ua, driverCode, moreInfo)
        var response = {
            refreshToken: rt,
            accessToken: at,
            ttl: process.env.DRIVER_RT_TTL_S,
            twoStepVerify: false
        }
        output.response(req, res, response)
    })
}

router.get('/payment/sep/:amount/:driverCode',
    (req, res) => {
        var redirectUrl = "https://" + req.headers.host + "/api/credit/sep/notify"
        db.requestSepPayment(req.params, process.env.SEP_MERCHANT_ID, result => {
            SepPayment.requestToken(result.amount, redirectUrl, result.resNum, result.merchantID, (token) => {
                var params = {
                    Token: token,
                    RedirectURL: redirectUrl
                };
                res.render('requestPayment.ejs', {
                    data: params,
                });
            }, (err) => {
                output.error(req, res, err, err)
            })
        }, err => {

            output.error(req, res, 'خطایی در رفتن به درگاه پرداخت رخ داده است', err)
        })
    })

router.get('/payment/sep-pg/:amount/:driverCode',
    (req, res) => {
        var redirectUrl = "https://" + req.headers.host + "/api/credit/sep-pg/notify"
        db.requestSepPGPayment(req.params, process.env.SEP_MERCHANT_ID, result => {
            SepPaymentPG.requestToken(result.amount, redirectUrl, result?.mobile, result.resNum, result.merchantID, (token) => {
                res.redirect("https://sep.shaparak.ir/OnlinePG/SendToken?token=" + token)
            }, (err) => {
                output.error(req, res, err, err)
            })
        }, err => {
            output.error(req, res, 'خطایی در رفتن به درگاه پرداخت رخ داده است', err)
        })
    })

router.get('/payment/sep-pg-neo/:amount/:driverCode',
    (req, res) => {
        var redirectUrl = "https://" + req.headers.host + "/api/credit/sep-pg/notify"
        db.requestSepPGPayment(req.params, process.env.SEP_MERCHANT_ID, result => {
            SepPaymentPG_NEO.requestToken(result.amount, redirectUrl, result?.mobile, result.resNum, result.merchantID, (result) => {
                res.redirect(result?.redirectUrl + "?token=" + result?.token)
            }, (err) => {
                output.error(req, res, err, err)
            })
        }, err => {
            output.error(req, res, 'خطایی در رفتن به درگاه پرداخت رخ داده است', err)
        })
    })
router.get('/rules', (req, res) => {
    // res.send("hello")
    // db.driverAcceptNotify(70)
})

module.exports = router;