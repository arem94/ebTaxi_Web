const express = require('express');
const router = express.Router();
const { body, query, validationResult } = require('express-validator');
const output = require('../../helper/output-V2');
const axios = require('axios');
const db = require('../../controller/db/credit');
const { requestToken, notifyStatus, checkRefNum } = require('../../controller/SepPayment');
const SepPaymentPG = require('../../controller/SepPaymentPG');


router.post('/notify',
    body('initialize_token').notEmpty().withMessage("initialize_token is empty"),
    body('unique_id').notEmpty().withMessage("unique_id is empty"),
    body('status').notEmpty().withMessage("status is empty"),
    body('driver_id').notEmpty().withMessage("driver_id is empty"),
    body('tracking_code').notEmpty().withMessage("tracking_code is empty"),
    output.validationError,
    (req, res) => {
        if (req.body.status == 'successfully')
            db.setAcceptPayment(req.body.unique_id, req.body.tracking_code, req.body.initialize_token)
        output.response(req, res, req.body)
    })

router.post('/sep/notify',
    (req, res) => {

        var state = req.body.State;
        var stateCode = req.body.StateCode;
        var TraceNo = req.body.TraceNo;

        var refNum = req.body.RefNum;
        var resNum = req.body.ResNum;
        var MID = req.body.MID;


        db.setAcceptPaymentSep(refNum, resNum, stateCode, notifyStatus(stateCode), (amount) => {
            checkRefNum(refNum, MID, amount, () => {
                db.setDonePaymentSep(resNum)

                res.render('successPayment.ejs', {
                    data: {
                        amount: amount,
                        resNum: resNum,
                        refNum: TraceNo,
                        return: ''
                    }
                });

            }, (err, type) => {
                res.render('failedPayment.ejs', {
                    data: {
                        resNum: resNum,
                        refNum: TraceNo,
                        msg: err
                    },
                });
            })
        }, (err, type) => {
            res.render('failedPayment.ejs', {
                data: {
                    resNum: resNum,
                    refNum: TraceNo,
                    msg: err
                },
            });
        })
    })

router.post('/sep-pg/notify',
    (req, res) => {

        var state = req.body.State;
        var stateCode = req.body.Status;
        var refNum = req.body.RefNum;
        var resNum = req.body.ResNum;
        var TerminalId = req.body.TerminalId;
        var TraceNo = req.body.TraceNo;
        var SecurePan = req.body.SecurePan;
        var HashedCardNumber = req.body.HashedCardNumber;
        var amount = req.body.Amount;

        db.setAcceptPaymentSepPG(refNum, resNum, stateCode, state, TraceNo, SecurePan, HashedCardNumber, amount, (amount) => {
            SepPaymentPG.checkRefNum(refNum, TerminalId, () => {
                db.setDonePaymentSep(resNum)

                res.render('successPayment.ejs', {
                    data: {
                        amount: amount,
                        resNum: resNum,
                        refNum: TraceNo,
                        return: ''
                    }
                });

            }, (err, type) => {
                res.render('failedPayment.ejs', {
                    data: {
                        resNum: resNum,
                        refNum: TraceNo,
                        msg: err
                    },
                });
            })
        }, (err, type) => {
            res.render('failedPayment.ejs', {
                data: {
                    resNum: resNum,
                    refNum: TraceNo,
                    msg: err
                },
            });
        })
    })

router.use('/mpp/notify', (req, res, next) => {
    // {
    //     accountBank: 'پرداخت الکترونیک اسمارتیز',
    //     amount: 10,
    //     amountPayable: 10,
    //     bankId: '18',
    //     bankName: 'اسمارتیز',
    //     description: 'پرداخت موفقیت آمیز بوده است',
    //     orderId: 'taxi13359043',
    //     referenceNumber: '5350040527205135455334599',
    //     responseCode: '100',
    //     terminalId: 'mashhadmunicipalitylive',
    //     verifyParams: ''
    // }

    var result = req.body;

    db.setAcceptPaymentMPP(result?.referenceNumber, result?.orderId, result?.responseCode, result?.description, result?.terminalId, result?.amount, () => { }, () => { })
})

router.use('/mpp/redirect', (req, res, next) => {
    //  two_step: 'false'
    res.redirect('https://mashhad133s.efspco.ir/pwa')
    // res.render('successPayment.ejs', {
    //     data: {
    //         amount: '',
    //         resNum: '',
    //         refNum: '',
    //         return: ''
    //     }
    // });
})

module.exports = router