const express = require('express');
const Validation = require('../../../helper/validation')
const { body, query, validationResult } = require('express-validator');

const router = express.Router();
const output = require('../../../helper/output');
const db = require('../../../controller/db/customersV3')
const axios = require('axios');
const sms = require('../../../controller/sms');
const basic = require('../../../config/basic');
const { validationError } = require('../../../helper/output');
const { authenticate } = require('passport');
const authentication = require('../../../helper/authentication');
const { isTrueSession } = require('../../../helper/authentication');
const SepPayment = require('../../../controller/SepPayment');
const SepPaymentPG = require('../../../controller/SepPaymentPG');


router.get('/check-app',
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

router.get('/login',
    (req, res) => {
        db.login(req.query, result => {
            if (result.verifyCode != 0)
                sms.sendSmsVerify(result.verifyCode, result.phoneNumber, process.env.AUTO_SMS_READ_HASHCODE_CUSTOMER)
            output.response(req, res, { status: true })
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


router.get('/verify',
    (req, res, next) => {
        console.log("Ssssssssssssssssssssssss")
        if (!req?.query?.token)
            return next()
        db.myCityVerify(res, req.query, result => {
            setTokenResponse(req, res, result.custCode, result?.phoneNumber, req.body?.deviceId, result, 0, result?.custName)
        }, (errStr, err) => {
            output.error(res, errStr, err, req)
        })
    },
    authentication.isTrueSession,
    (req, res, next) => {
        if (!req?.query?.refresh)
            return next()

        db.checkUser(res, req.userInfo.moreInfo, result => {
            setTokenResponse(req, res, req.userInfo.moreInfo.userCode, req.userInfo.moreInfo.phoneNumber, req.userInfo.moreInfo.deviceId, {}, req.userInfo.priority, req.userInfo.moreInfo?.custName)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    },
    query('phoneNumber').notEmpty().withMessage(" شماره همراه وارد نشده است"),
    query('verifyCode').notEmpty().withMessage("کد تایید وارد نشده است"),
    query('deviceId').notEmpty().withMessage("شناسه دستگاه وارد نشده است"),
    output.validationError,
    (req, res, next) => {
        db.verifyCode(res, req.query, result => {
            if (result?.status)
                setTokenResponse(req, res, result.custCode, result.phoneNumber, req?.body?.deviceId, result, 1, result?.custName)
            else
                output.error200(req, res, result.msg)
        }, (errStr, err) => {
            output.error(res, errStr, err, req)
        })
    })

router.get('/trip/details',
    query('uuid').notEmpty().withMessage("کد سفر ارسال نشده است"),
    output.validationError,
    (req, res) => {
        db.getTripDetails(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/trip/check-status', output.accessError,
    (req, res) => {
        db.checkTrip(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

async function setTokenResponse(req, res, userCode, phoneNumber, deviceId, result, priority, custName) {
    var moreInfo = {
        phoneNumber: phoneNumber,
        deviceId: deviceId,
        userCode: userCode,
        custName: custName,
        priority: priority

    }

    await authentication.addSession(process.env.CUSTOMER_CONCURRENT_USER, process.env.CUSTOMER_RT_TTL_S, req.ipv4, req.ua, userCode, moreInfo, err => {
        output.error(res, 'شرمنده خطای در اعطای دسترسی به شما رخ داده', err, req)
    }, async rt => {
        var at = await authentication.generateAccessToken(req.ipv4, req.ua, userCode, moreInfo)
        var response = {
            refreshToken: rt,
            accessToken: at,
            ttl: process.env.CUSTOMER_RT_TTL_S
        }
        output.response(req, res, response, result.status)
    }, priority)
}


router.get('/trip/direct-payment/:amount/:tripUUID', output.accessError,
    (req, res) => {
        db.getDirectPaymentId(req.params.tripUUID, req.params.amount, 'MPP', (result) => {
            let data = JSON.stringify({
                "orderId": result.orderId,
                "transactionType": "buy",
                "senderType": "real",
                "senderWalletId": result.natCode,
                "senderPhone": result.mobile,
                "senderFirstName": result.firstName,
                "senderLastName": result.lastName,
                "senderBirthday": result.birthDate,
                "recipientMerchantId": result.drvNatCode,
                "amount": result.amount,
                "verifyUrl": "https://mashhad133s.efspco.ir/api/credit/mpp/notify",
                "redirectUrl": "https://mashhad133s.efspco.ir/api/credit/mpp/redirect",
                "service": "taxi133-fare",
                "endpoint": "18"
            });


            let config = {
                method: 'post',
                maxBodyLength: Infinity,
                url: 'https://ipg.mashhad.ir/api/ipg/v1/paylink',
                headers: {
                    'apikey': '21777',
                    'token': 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCIsImtpZCI6Im15c2VsZiJ9.eyJuYW1lIjoiTW9iaW5uZXQtSVBHIiwiYnkiOiJBRUMifQ.ZfWc0oowT6pc8zi6ZpwZ9zN8j-2HPo2RoUwN-8Gg1Pg',
                    'Content-Type': 'application/json',
                },
                data: data
            };

            axios.request(config)
                .then((response) => {
                    var payInfo = response.data.data.paymentModeInfo[0]
                    // payInfo.terminalId,
                    res.redirect(payInfo.url);
                })
                .catch((error) => {
                    console.log(error);
                });
        })
    }
)
// router.get('/trip/direct-payment/:amount/:tripUUID', output.accessError,
//     (req, res) => {
//         db.getDirectPaymentId(req.params.tripUUID, req.params.amount, '88022001002', (redirectUrl) => {
//             res.redirect(redirectUrl);
//             res.render('requestPayment.ejs', {
//                 data: params,
//             });
//         })
//     }
// )

router.get('/payment/sep/:amount/:userCode',
    (req, res) => {
        var redirectUrl = "https://" + req.headers.host + "/api/credit/sep/notify"
        db.requestSepPayment(req.params, process.env.SEP_MERCHANT_ID_CUST, result => {

            SepPayment.requestToken(result.amount, redirectUrl, result.resNum, result.merchantID, (token) => {
                var params = {
                    Token: token,
                    RedirectURL: redirectUrl
                };

                res.render('requestPayment.ejs', {
                    data: params,
                });

            }, (err) => {
                output.error(res, err, err, req)
            })
        }, err => {
            output.error(res, 'خطایی در رفتن به درگاه پرداخت رخ داده است', err, req)
        })
    })

router.get('/payment/sep-pg/:amount/:userCode',
    (req, res) => {
        var redirectUrl = "https://" + req.headers.host + "/api/credit/sep-pg/notify"
        db.requestSepPaymentPG(req.params, process.env.SEP_MERCHANT_ID_CUST, result => {
            SepPaymentPG.requestToken(result.amount, redirectUrl, result?.mobile, result.resNum, result.merchantID, (token) => {

                res.redirect("https://sep.shaparak.ir/OnlinePG/SendToken?token=" + token)
            }, (err) => {
                output.error(res, err, err, req)
            })
        }, err => {
            output.error(res, 'خطایی در رفتن به درگاه پرداخت رخ داده است', err, req)
        })
    })


//Mashhad Payment Portal
router.get('/payment/MPP/:tripCode/:driverCode',
    (req, res) => {
        var redirectUrl = "https://" + req.headers.host + "/api/credit/sep-pg/notify"
        db.requestMPPPayment(req.params, result => {

            SepPaymentPG.requestToken(result.amount, redirectUrl, result?.mobile, result.resNum, result.merchantID, (token) => {
                res.redirect("https://sep.shaparak.ir/OnlinePG/SendToken?token=" + token)
            }, (err) => {
                output.error(req, res, err, err)
            })
        }, err => {
            output.error(req, res, 'خطایی در رفتن به درگاه پرداخت رخ داده است', err)
        })
    })

module.exports = router;