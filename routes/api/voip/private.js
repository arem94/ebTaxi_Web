const express = require('express');
const router = express.Router();
const { body, query, validationResult } = require('express-validator');
const output = require('../../../helper/output-V2');
const axios = require('axios');
const db = require('../../../controller/db/voip');
const driverDB = require('../../../controller/db/driversV3');


router.post('/callerId',
    (req, res) => {
        db.saveCallerId(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, err, err)
        })
    })



router.put('/action-code',
    (req, res) => {
        db.updateActionCode(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, err, err)
        })
    })

router.put('/replay-status',
    (req, res) => {
        db.updateReplyStatus(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, err, err)
        })
    })

router.get('/drvcode-2-drvmobile/:driverCode',
    (req, res) => {
        db.drvCode2drvMobile(req?.params?.driverCode, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, err, err)
        })
    })
router.get('/drvcode-2-gstmobile/:driverCode',
    (req, res) => {
        db.drvCode2gstMobile(req?.params?.driverCode, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, err, err)
        })
    })
router.get('/drvmobile-2-drvcode/:driverMobile',
    (req, res) => {
        db.drvMobile2drvCode(req?.params?.driverMobile, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, err, err)
        })
    })
router.get('/drvmobile-2-gstmobile/:driverMobile',
    (req, res) => {
        db.drvMobile2gstMobile(req?.params?.driverMobile, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, err, err)
        })
    })
router.get('/gstmobile-2-drvmobile/:guestMobile',
    (req, res) => {
        db.gstMobile2drvMobile(req?.params?.guestMobile, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, err, err)
        })
    })

router.get('/op-info',
    (req, res) => {
        db.getOperatorInfo(req?.query, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, err, err)
        })
    })
router.get('/trip/status-by-tel/:tel',
    (req, res) => {
        db.getTripStatusByTel(req?.params?.tel, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, err, err)
        })
    })


router.post('/ring',
    (req, res) => {
        db.addRing(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, err, err)
        })
    })
router.post('/trip/accept-notify/:tripCode',
    (req, res) => {
        driverDB.driverAcceptNotify(req?.params?.tripCode)
        output.response(req, res, { status: true, msg: 'پیام در صف ارسال قرار گرفت' })
    })

router.post('/call/info',
    (req, res) => {

        db.addCallInfo(req?.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, err, err)
        })
    })

router.post('/outbound-call',
    (req, res) => {

        db.addOutboundCallDetails(req?.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, err, err)
        })
    })

router.delete('/trip',
    (req, res) => {
        db.tripCancel(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, err, err)
        })
    })

router.post('/driver/station-io',
    (req, res) => {
        db.stationIO(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, err, err)
        })
    })

router.get('/verify',
    (req, res) => {
        db.verifyMobile(req.query, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, err, err)
        })
    })




module.exports = router