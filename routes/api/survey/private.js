const express = require('express');
const router = express.Router();
const { body, query, validationResult } = require('express-validator');
const db = require('../../../controller/db/drivers');
const output = require('../../../helper/output');


router.get('/documents', output.accessError,
    (req, res) => {
        db.GetDocument(req.query, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.post('/documents', output.accessError,
    // body('fields').notEmpty().withMessage("اطلاعات وارد نشده است"),
    body('docTypeId').notEmpty().withMessage("نوع مدرک وارد نشده است"),
    output.validationError,
    (req, res) => {
        db.InsertDocument(req.body, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.put('/systemIO', output.accessError,
    // body('fields').notEmpty().withMessage("اطلاعات وارد نشده است"),
    body('status').notEmpty().withMessage("وضعیت مشخص نشده است"),
    output.validationError,
    (req, res) => {
        db.systemIO(req.body, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.get('/credit', output.accessError,
    (req, res) => {
        db.getCredit(req.query, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.post('/credit', output.accessError,
    body('price').notEmpty().withMessage("مبلغ وارد نشده است"),
    body('cardNumber').notEmpty().withMessage("شماره کارت وارد نشده است"),
    body('trackingCode').notEmpty().withMessage("کد پیگیری وارد نشده است"),
    body('bankName').notEmpty().withMessage("نام بانک وارد نشده است"),
    output.validationError,
    (req, res) => {
        db.addCreditInfo(req.body, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.get('/credit/transactions', output.accessError,
    (req, res) => {
        db.getCreditTransactions(req.query, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.get('/station', output.accessError,
    (req, res) => {
        db.getStation(req.query, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.put('/station', output.accessError,
    body('status').notEmpty().withMessage("وضعیت مشخص نشده است"),
    output.validationError,
    (req, res) => {
        db.stationIO(req.body, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.post('/check-status', output.accessError,
    body('lat').notEmpty().withMessage("وضعیت مشخص نشده است"),
    body('lng').notEmpty().withMessage("وضعیت مشخص نشده است"),
    body('bearing').notEmpty().withMessage("وضعیت مشخص نشده است"),
    body('speed').notEmpty().withMessage("وضعیت مشخص نشده است"),
    body('isMock').notEmpty().withMessage("وضعیت مشخص نشده است"),
    output.validationError,
    (req, res) => {
        db.checkStatus(req.body, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.get('/trip/history', output.accessError,
    (req, res) => {
        db.getTripHistory(req.query, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.get('/trip/active', output.accessError,
    (req, res) => {
        db.getTripActive(req.query, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.post('/trip/accept', output.accessError,
    body('tripCode').notEmpty().withMessage("کد سفروارد نشده است"),
    output.validationError,
    (req, res) => {
        db.tripAccept(req.body, result => {
            output.response(req,res, result, result.status)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.get('/trip/details', output.accessError,
    query('tripCode').notEmpty().withMessage("کد سفر ارسال نشده است"),
    output.validationError,
    (req, res) => {
        db.getTripDetails(req.query, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.get('/contacts', output.accessError,
    (req, res) => {
        db.getContacts(req.query, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.post('/trip/finished', output.accessError,
    body('tripCode').notEmpty().withMessage("کد سفر ارسال نشده است"),
    body('receivedAmount').notEmpty().withMessage("هزینه اعلامی را وارد نمایید"),
    output.validationError,
    (req, res) => {
        db.tripFinished(req.body, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.put('/trip/pug', output.accessError,
    body('tripCode').notEmpty().withMessage("کد سفر ارسال نشده است"),
    output.validationError,
    (req, res) => {
        db.tripPUG(req.body, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.get('/trip/free', output.accessError,
    (req, res) => {
        db.getTripFree(req.query, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.post('/messages', output.accessError,
    (req, res) => {
        db.addMessage(req.body, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.get('/messages', output.accessError,
    (req, res) => {
        db.getMessage(req.query, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.post('/sos', output.accessError,
    (req, res) => {
        db.addSOS(req.body, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.get('/score', output.accessError,
    (req, res) => {
        db.getScore(req.query, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.get('/turn-over', output.accessError,
    (req, res) => {
        db.getTurnOver(req.query, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

router.put('/image', output.accessError,
    body('streamId').notEmpty().withMessage("کد عکس ارسال نشده است"),
    output.validationError,
    (req, res) => {
        db.updateImageProfile(req.body, result => {
            output.response(req,res, result)
        }, err => {
             output.error(res, 'خطایی در پردازش داده ها رخ داده است', err,req)
        })
    })

module.exports = router;