const express = require('express');
const validation = require('../../../helper/validation')
const { body, query, validationResult } = require('express-validator');
const router = express.Router();
const output = require('../../../helper/output');
const db = require('../../../controller/db/survey')


/**
 * @swagger
 * /api/survey/public/driver-position:
 *   get:
 *     parameters:
 *        - name: refNum
 *          in: query
 *          required: true
 *          description: a String Refrence Number 
 *     tags: 
 *        - Survey-Public 
 *     description: دریافت موقیعت راننده 
 *     responses:
 *       200:
 *         description: Returns a mysterious string.
 */
router.get('/driver-position', output.accessError,
    query('refNum').notEmpty().withMessage("کد پیگیری وارد نشده است"),
    output.validationError,
    (req, res) => {
        db.getDriverPosition(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })



/**
 * @swagger
 * /api/survey/public/trip:
 *   get:
 *     parameters:
 *        - name: refNum
 *          in: query
 *          required: true
 *          description: a String Refrence Number 
 *     tags: 
 *        - Survey-Public 
 *     description: دریافت جزییات سفر
 *     responses:
 *       200:
 *         description: Returns a mysterious string.
 */
router.get('/trip', output.accessError,
    query('refNum').notEmpty().withMessage("کد پیگیری وارد نشده است"),
    output.validationError,
    (req, res) => {
        db.getTripDetails(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

/**
 * @swagger
 * /api/survey/public/rating:
 *   post:  
 *     parameters:
 *        - name: body
 *          in: body
 *          schema:
 *            type: object
 *            required:
 *                - refNum
 *                - rate
 *                - ratingItems
 *                - feedbackText
 *            properties:
 *                refNum:
 *                    type: string
 *                rate:
 *                    type: string       
 *                ratingItems:
 *                    type: string
 *                feedbackText:
 *                    type: string       
 *     tags: 
 *        - Survey-Public 
 *     description: ثبت نظر برای سفر
 *     responses:
 *       200:
 *         description: Returns a mysterious string.
 */
router.post('/rating', output.accessError,
    query('refNum').notEmpty().withMessage("کد پیگیری وارد نشده است"),
    query('rate').notEmpty().withMessage("امتیاز وارد نشده است"),
    output.validationError,
    (req, res) => {
        db.addRating(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

/**
 * @swagger
 * /api/survey/public/rating/items:
 *   get:
 *     parameters:
 *        - name: refNum
 *          in: query
 *          required: true
 *          description: a String Refrence Number 
 *     tags: 
 *        - Survey-Public 
 *     description: دریافت گزینه های امتیاز دهی به سفر
 *     responses:
 *       200:
 *         description: Returns a mysterious string.
 */
router.get('/rating/items', output.accessError,
    query('refNum').notEmpty().withMessage("کد پیگیری وارد نشده است"),
    output.validationError,
    (req, res) => {
        db.getRatingItems(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })



module.exports = router;