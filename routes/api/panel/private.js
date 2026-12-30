const express = require('express');
const router = express.Router();
const { body, query, validationResult } = require('express-validator');
const Validation = require('../../../helper/validation');
const db = require('../../../controller/db/panel')
const output = require('../../../helper/output-V2');
const geography = require('../../../controller/geography');
const coreDB = require('../../../controller/db/core');
const driverDB = require('../../../controller/db/driversV3');
const operatorDB = require('../../../controller/db/operator');
const voipDB = require('../../../controller/db/voip');
const { default: axios } = require('axios');
const log = require('../../../helper/log');
const { yyyymmdd, hhmmss, yyyymmddhhmm } = require('../../../helper/dateHelper');

const { createProxyMiddleware } = require("http-proxy-middleware");
const { searchAddress } = require('../../../controller/db/address');
const { editTripHandler, reProcessPrice } = require('../../../controller/db/trip');
const { accessibilities, accessibilitesInsert, accessibilitesUpdate, accessibilitesDelete, cities, citiesUpdate } = require('../../../controller/db/basic');
const { getUsers, isUsernameValidation, addUser, editUser, userDetails, userBlockOptions, userBlok, userBlockRemove, userReportLogin, userReportStatus, userCheckOldPassword, userChangePassword, validatePassword } = require('@/controller/db/users');
const zxcvbn = require('zxcvbn');
const { feedbackReports, feedbackReportsResult, getRatingitems } = require('@/controller/db/opTripFeedback');

router.use('/', (req, res, next) => {
    req.query = {
        ...req.query,
        _userCode: req.userInfo.moreInfo.userCode,
        _companyCode: req.userInfo.moreInfo.companyCode,
        _lineCode: req.userInfo.moreInfo.lineCode,
        period: req.headers['x-period']
    }

    req.body = {
        ...req.body,
        ...req.query,
        _userCode: req.userInfo.moreInfo.userCode,
        _companyCode: req.userInfo.moreInfo.companyCode,
        _lineCode: req.userInfo.moreInfo.lineCode,
        period: req.headers['x-period']
    }

    next()
})
router.get('/basic-info',
    async (req, res) => {
        try {
            const userCode = req.body._userCode
            const result = await db.getBasicInfo(userCode)
            output.response(req, res, result)
        } catch (err) {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        }
    })


router.get('/driver',
    (req, res) => {
        db.getDrivers(req.body, result => {
            if (req.body.offset == -1) {
                const ee = result.map((item) => ({
                    "کد راننده": item.smartCode,
                    "نام": item.firstName,
                    "نام خانوادگی": item?.lastName,
                    "نام پدر": item.fatherName,
                    "تاریخ تولد": yyyymmdd(item?.birthDate),
                    "شماره شناسنامه": item?.birthCert,
                    "کد ملی": item?.natCode,
                    "محل تولد": item?.birthPlace,
                    "تحصیلات": item?.education,
                    "موبایل": item?.mobile,
                    "تلفن": item?.tel,
                    "جنسیت": item?.gender,
                    "وضعیت تاهل": item?.married,
                    "آدرس": item?.addr,
                    "کد پستی": item?.zipCode,
                    "نام بانک": item?.bankName,
                    "شماره حساب": item?.bankAccNum,
                    "شماره شبا": item?.bankIBAN,
                    "شماره کارت بانکی ": item?.bankCardNum,
                    "شماره گواهینامه": item?.dlNum,
                    "محل صدور گواهینامه": item?.dlPlace,
                    "مدت اعتبار گواهینامه": item?.dlDuration,
                    "تاریخ صدور گواهینامه": item?.dlIssueDate,
                    "محدودیت رانندگی با سمعک": item?.dlHearing,
                    "محدودیت رانندگی با عینک": item?.dlGlasses,
                    "وضعیت نظام وظیفه": item?.dutyStatus,
                    "شماره کارت پایان خدمت": item?.dutyCardNum,
                    "تاریخ پایان خدمت": item?.dutyEndDate,
                    "وضعیت ایثارگری": item?.dutyIsaar,
                    "درصد جانبازی": item?.dutyIsaarPercent,
                    "وضضعیت مسدودی": item?.isLock,
                    "RFID": item?.RFID
                }));
                output.excelResponse(req, res, ee)
            } else {
                output.response(req, res, result)
            }
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.post('/driver',
    (req, res) => {
        db.addDriver(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.post('/driver-mcs',
    (req, res) => {
        var url = process.env.MCS_SERVER_ADDRESS + '/mcs/api/update-driver/' + req?.body?.natCode
        log.red(url)
        axios.get(url).then(data => {
            // login(req, res)
            output.response(req, res, { status: true, msg: 'کد ملی وارد شده در سامانه جامع یافت و با موفقیت اطلاعات دریافت شد ' })
        }).catch(err => {
            if (err?.response?.status == 405) {
                var data = err?.response?.data;
                output.error(req, res, data?.message, data)
            } else {
                output.error(req, res, "خطا در دریافت اطلاعات از سامانه جامع")
            }
        });
    })


router.put('/user/change-password',
    body('password')
        .isLength({ min: 8 })
        .withMessage('رمز عبور باید حداقل ۸ کاراکتر باشد')
        .matches(/[a-zA-Z]/)
        .withMessage('رمز عبور باید شامل حروف انگلیسی باشد')
        .matches(/[0-9]/)
        .withMessage('رمز عبور باید شامل عدد باشد')
        .matches(/[^a-zA-Z0-9]/)
        .withMessage('رمز عبور باید شامل حداقل یک کاراکتر خاص باشد')
        .custom((password) => {
            const result = zxcvbn(password);
            if (result.score < 2) {
                throw new Error(
                    "رمز عبور ضعیف است. لطفاً رمز پیچیده‌تری انتخاب کنید"
                );
            }
            return true;
        }),
    body('passwordCheck')
        .custom((value, { req }) => {
            if (value !== req.body.password) {
                throw new Error('تکرار رمز عبور با رمز عبور مطابقت ندارد');
            }
            return true;
        }),
    body('oldPassword')
        .custom(async (value, { req }) => {
            const status = await userCheckOldPassword(req.body._userCode, value);
            if (status) {
                throw new Error('کلمه عبور قدیم مطابقت ندارد');
            }
            return true;

        }),
    output.validationError,
    async (req, res) => {
        try {
            var params = {
                userCode: req.body._userCode,
                password: req.body.password,
                checkPassword: req.body.checkPassword,
            }
            await userChangePassword(params)
            output.response(req, res, { status: true })

        } catch (err) {
            output.error(req, res, 'خطایی در تغییر کلمه عبور رخ داده است', err)
        }
    })

router.post('/user',

    body('username')
        .notEmpty()
        .withMessage("نام کاربری را وارد نمایید")
        .custom(async (value, { req }) => {
            if ((req?.body?.userCode ?? 0) == 0) {
                var isValid = await isUsernameValidation(value)
                if (!isValid)
                    throw new Error('نام کاربری تکراری است');
            }
            return true;
        }),
    body('fullName')
        .notEmpty()
        .withMessage("نام را وارد نمایید"),
    body('mobile')
        .notEmpty()
        .withMessage("همراه را وارد نمایید"),
    body('natCode')
        .notEmpty()
        .withMessage("کد ملی را وارد نمایید")
        .custom(async (value, { req }) => {
            if (req?.body?.natCode?.length != 10) {
                throw new Error('کد ملی اشتباه است');
            }
            return true;
        }),
    body('iban')
        .notEmpty()
        .withMessage("شماره شبا را وارد نمایید"),
    body('companyCode')
        .notEmpty()
        .withMessage("شرکت را انتخاب نمایید"),

    body('password')
        .isString()
        .withMessage('رمز عبور الزامی است')
        .bail()
        .custom(async (password, { req }) => {
            const errors = await validatePassword(password);
            if (errors.length) {
                throw new Error(errors.join('\n'));
            }

            return true;
        }),
    body('userGroupCode')
        .notEmpty()
        .withMessage("گروه کاربر را انتخاب نمایید"),

    body('passwordCheck')
        .custom((value, { req }) => {
            if (value !== req.body.password) {
                throw new Error('تکرار رمز عبور با رمز عبور مطابقت ندارد');
            }
            return true;
        }),

    output.validationError,
    (req, res) => {

        if (req.body?.userCode > 0) {
            editUser(req.body)
        } else {
            addUser(req.body)
        }

        output.response(req, res, { status: true })


        // db.addUser(req.body, result => {
        // }, (err) => {
        //     output.error(req, res, err, err)
        // })
    })
router.delete('/user',
    (req, res) => {
        db.removeUser(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/user',
    async (req, res) => {
        var params = req?.body
        try {
            if (req.body.offset == -1) {
                output.excelResponsePaged(req, res, params, getUsers)
            } else {
                var pageSize = 100
                var offset = req.body?.offset / pageSize;
                var v1 = req.body?.offset % pageSize;
                if (v1 > 0)
                    offset = offset + 1
                var result = await getUsers(offset, pageSize, false, params)
                output.response(req, res, result)
            }

            // var result = await getUsers(params?.offset, 100, params)
            // output.response(req, res, result)

        } catch (err) {
            console.log(err)
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        }
    })

// router.post('/shift/report',
//     async (req, res) => {
//         if (req.body.offset == -1) {
//             output.excelResponsePaged(req, res, req.body, db.getShiftReport)
//         } else {
//             var pageSize = 100
//             var offset = req.body?.offset / pageSize;
//             var v1 = req.body?.offset % pageSize;
//             if (v1 > 0)
//                 offset = offset + 1
//             var result = await db.getShiftReport(offset, pageSize, false, req.body)
//             output.response(req, res, result)
//         }
//     })



router.get('/user/block-reasons',
    async (req, res) => {
        try {
            var result = await userBlockOptions()
            output.response(req, res, result)
        } catch (err) {
            console.log(err)
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        }
    })

/**
 * @swagger
 * /api/panel/user/block:
 *   put:
 *     summary: مسدود سازی کاربر
 *     tags:
 *       - Panel-Private
 *     parameters:
 *       - in: body
 *         name: body
 *         required: true
 *         schema:
 *           type: object
 *           required:
 *             - reasonCode
 *             - description
 *             - toTime
 *             - userCode
 *           properties:
 *             reasonCode:
 *               type: integer
 *               description: کد دلیل مسدودسازی
 *             description:
 *               type: string
 *               description: توضیحات مسدودسازی
 *             toTime:
 *               type: string
 *               description: زمان پایان مسدودسازی
 *             userCode:
 *               type: integer
 *               description: کد کاربر
 */
router.put('/user/block',
    body('userCode').notEmpty().withMessage("کد کاربر وارد نشده است"),
    body('description').notEmpty().withMessage("توضیحات وارد نشده است"),
    body('reasonCode').notEmpty().withMessage("دلیل  وارد نشده است"),
    body('toTime').notEmpty().withMessage("زمان مسدودی وارد نشده است"),
    output.validationError,

    async (req, res) => {
        try {
            const params = req.body
            var result = await userBlok(params)
            output.response(req, res, result)
        } catch (err) {
            console.log(err)
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        }
    })


/**
 * @swagger
 * /api/panel/user/block:
 *   post:
 *     summary: فعال سازی کاربر
 *     tags:
 *       - Panel-Private
 *     parameters:
 *       - in: body
 *         name: body
 *         required: true
 *         schema:
 *           type: object
 *           required:
 *             - userCode
 *           properties:
 *             userCode:
 *               type: integer
 *               description: کد کاربر
 */
router.post('/user/block',
    body('userCode').notEmpty().withMessage("کد کاربر وارد نشده است"),
    output.validationError,
    async (req, res) => {
        try {
            const params = req.body
            var result = await userBlockRemove(params)
            output.response(req, res, result)
        } catch (err) {
            console.log(err)
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        }
    })

router.get('/user/details',
    async (req, res) => {
        var params = req?.body
        try {
            var result = await userDetails(params)
            output.response(req, res, result)
        } catch (err) {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        }
    })

router.get('/group',
    (req, res) => {
        db.getGroups(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/group/member',
    (req, res) => {
        db.getGroupMembers(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.delete('/group/member',
    (req, res) => {
        db.deleteMemberFromGroup(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.post('/group/member',
    (req, res) => {
        db.insertMemberToGroup(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.put('/group',
    (req, res) => {
        db.updateGroup(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.delete('/group',
    (req, res) => {
        db.deleteGroup(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.delete('/driver',
    (req, res) => {
        db.deleteDriver(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/driver/lock',
    (req, res) => {

        db.getDriverLocks(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.post('/driver/lock',
    body('smartCode').notEmpty().withMessage("راننده به درستی انتخاب نشده است"),
    output.validationError,
    (req, res) => {

        db.lockDriver(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.put('/driver/lock',
    (req, res) => {
        db.unlockDriver(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


router.get('/car',
    (req, res) => {
        db.getCars(req.body, result => {
            if (req.body.offset == -1) {
                const ee = result.list.flatMap((item) => {
                    if (Array.isArray(item.owners) && item.owners.length > 0) {
                        // اگر مالک وجود دارد
                        return item.owners.map((owner) => ({
                            "کد خودرو": item.carCode,
                            "پلاک دو رقمی": item.p2,
                            "پلاک حرف": item.ph,
                            "پلاک سه رقمی": item.p3,
                            "پلاک ایران": item.pIran,
                            "شماره شاسی": item.chassisNum,
                            "شماره vin": item.vinNum,
                            "شماره موتور": item.engineNum,
                            "سال ساخت": item.buildYear,
                            "رنگ": item.color,
                            "نوع خودرو": item.carTypeName,
                            "نوع سوخت": item.oilType,
                            "شماره بیمه نامه": item.insuranceNum,
                            "تاریخ بیمه": yyyymmdd(item.insuranceDate),
                            "تاریخ اتمام معاینه فنی": yyyymmdd(item.technicalDate),
                            "شماره خط تاکسیرانی": item.lineCode,
                            "کد در خط": item.driverCode,
                            "شروع فعالیت": yyyymmdd(item.fromDate),
                            "پایان فعالیت": yyyymmdd(item.toDate),
                            "نام خط": item.lineName,
                            "کلاس": item.classCode,
                            "کد شرکت": item.companyCode,
                            "وضعیت مسدودی": item.isLock,
                            "شماره پروانه بهره بردار": yyyymmdd(item.operatorLisenceDate),
                            "تاریخ اعتبار پروانه": item.operatorLisenceNum,

                            // اطلاعات مالک
                            "کد هوشمند مالک": owner.smartCode,
                            "نام": owner.firstName,
                            "نام خانوادگی": owner.lastName,
                            "کد ملی": owner.natCode,
                            "شماره موبایل": owner.mobile,
                            "شروع مالکیت": owner.fromDate,
                            "پایان مالکیت": owner.toDate,
                            "نوع مالکیت": owner.type
                        }));
                    } else {
                        // اگر مالک وجود ندارد
                        return [{
                            "کد خودرو": item.carCode,
                            "پلاک دو رقمی": item.p2,
                            "پلاک حرف": item.ph,
                            "پلاک سه رقمی": item.p3,
                            "پلاک ایران": item.pIran,
                            "شماره شاسی": item.chassisNum,
                            "شماره vin": item.vinNum,
                            "شماره موتور": item.engineNum,
                            "سال ساخت": item.buildYear,
                            "رنگ": item.color,
                            "نوع خودرو": item.carTypeName,
                            "نوع سوخت": item.oilType,
                            "شماره بیمه نامه": item.insuranceNum,
                            "تاریخ بیمه": item.insuranceDate,
                            "تاریخ اتمام معاینه فنی": item.technicalDate,
                            "شماره خط تاکسیرانی": item.lineCode,
                            "کد در خط": item.driverCode,
                            "شروع فعالیت": item.fromDate,
                            "پایان فعالیت": item.toDate,
                            "نام خط": item.lineName,
                            "کلاس": item.classCode,
                            "کد شرکت": item.companyCode,
                            "وضعیت مسدودی": item.isLock,
                            "شماره پروانه بهره بردار": item.operatorLisenceDate,
                            "تاریخ اعتبار پروانه": item.operatorLisenceNum,

                            // مقادیر خالی برای مالک
                            "کد هوشمند مالک": "",
                            "نام": "",
                            "نام خانوادگی": "",
                            "کد ملی": "",
                            "شماره موبایل": "",
                            "شروع مالکیت": "",
                            "پایان مالکیت": "",
                            "نوع مالکیت": ""
                        }];
                    }
                });

                output.excelResponse(req, res, ee)
            } else {
                output.response(req, res, result)
            }
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/report/taximeter',
    (req, res) => {
        db.getReportTaximeter(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/report/trip-count',
    (req, res) => {

        db.getReportTripCount(req.body, result => {
            if (req.body.offset == -1) {
                output.excelResponse(req, res, result)
            } else {
                output.response(req, res, result)
            }
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/report/time-line',
    (req, res) => {
        db.getReportTimeLine(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/report/turnover-at-time',
    (req, res) => {
        db.getTurnOverAtTime(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/report/verify',
    (req, res) => {
        db.getReportVerifyCode(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/report/RFIDs',
    (req, res) => {
        db.getRFIDs(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/report/driver/location',
    (req, res) => {
        db.getDriversLocation(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/report/driver/route',
    (req, res) => {
        db.getDriverRoute(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/report/station/count-in-que',
    (req, res) => {

        db.getReportCountInQue(req.body, result => {
            if (req.body.offset == -1) {
                output.excelResponse(req, res, result)
            } else {
                output.response(req, res, result)
            }
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/report/point-io/que-io',
    (req, res) => {
        db.getReportQueIO(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/report/driver/trip-count',
    (req, res) => {
        db.getReportDriverTripCount(req.body, result => {
            if (req.body.offset == -1) {
                const ee = result.map((item) => ({
                    "ردیف": item.rowNumber,
                    "تعداد کل": item.tripCount,
                    "تعداد لغو شده ها": item.cancelTripCount,
                    "کد خط": item.lineCode,
                    "کد ملی": item?.natCode,
                    "همراه": item.mobile,
                    "نام": item.driverName,
                    "نوع راننده": item.driverType,
                    "پلاک": item.plaque,
                    "کد در خط": item.driverCode,
                    "کد راننده": item.smartCode,
                    "کد خودرو": item.carCode
                }));
                output.excelResponse(req, res, ee)
            } else {
                output.response(req, res, result)
            }
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/report/driver/trip-count/natcode',
    (req, res) => {
        db.getReportDriverTripCountNatCode(req.body, result => {
            if (req.body.offset == -1) {
                const ee = result.map((item) => ({
                    "ردیف": item.rowNumber,
                    "تعداد کل": item.tripCount,
                    "تعداد لغو شده ها": item.cancelCnt,
                    "تعداد موفق": item.successCnt,

                    "کد خط": item.lineCode,
                    "کد ملی": item?.natCode,
                    "همراه": item.mobile,
                    "نام": item.driverName,
                    "نوع راننده": item.driverType,
                    "پلاک": item.plaque,
                    "کد در خط": item.driverCode,
                    "کد راننده": item.smartCode,
                    "کد خودرو": item.carCode
                }));
                output.excelResponse(req, res, ee)
            } else {
                output.response(req, res, result)
            }
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/report/point-io/total-trip-month',
    (req, res) => {
        db.getReportTotalTripMonth(req.body, result => {

            if (req.body.offset == -1) {
                output.excelResponse(req, res, result)
            } else {
                output.response(req, res, result)
            }
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/report/point-io/total-trip-hour',
    (req, res) => {
        db.getReportTotalTripHour(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


router.get('/report/trip/hourly/chart',
    (req, res) => {
        db.getReportTripCountHourlyChart(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


router.get('/report/trip/daily/chart',
    (req, res) => {
        db.getReportTripCountDailyChart(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/report/trip/monthly/chart',
    (req, res) => {
        db.getReportTripCountMonthlyChart(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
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


router.get('/car/basic-data',
    (req, res) => {
        db.getCarBasic(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.put('/car',
    (req, res) => {
        db.updateCar(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


router.get('/car/line/auto',
    (req, res) => {
        db.getCarLineAuto(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })




router.get('/car/owner',
    (req, res) => {
        db.getCarOwnerHistory(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/trip/monit',
    (req, res) => {

        db.getMonitInfo({
            ...req.body
        }, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.put('/trip/refresh-price',
    async (req, res) => {
        await reProcessPrice(req?.body?.tripCode, req?.body?._userCode)
        output.response(req, res, { status: true, msg: "با موفقیت به روز گردید" })
    })


router.get('/trip/monit/part2',
    (req, res) => {
        axios.get("http://192.168.3.251:2030/api/voip/QueueMembersInfo").then(res => {
            var sumAvalibale = 0
            JSON.parse(res.data)[0].map((item_, index) => {
                var item = item_.split(',')
                if (item[2] == '1') {
                    sumAvalibale++;
                }
            })
            output.response(req, res, sumAvalibale)

        })
    })
router.get('/cities',
    async (req, res) => {
        const result = await cities()
        output.response(req, res, result)
    })
router.put('/cities',
    async (req, res) => {
        const result = await citiesUpdate(req?.body)
        output.response(req, res, result)
    })

router.get('/trip/callto',
    (req, res) => {

        db.directCall(req.body._userCode, req.body.tripCode, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })

    })
router.post('/driver/accessibility',
    (req, res) => {

        db.getDriverAccessibility(req?.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.post('/driver/accessibility/history',
    (req, res) => {

        db.getDriverAccessibilityHistory(req?.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })

    })

router.get('/trip/reserve',
    (req, res) => {
        db.getReserveList(req.body, result => {
            if (req.body.offset == -1) {
                const ee = result.map((item) => ({
                    "نام مهمان": item?.customerName,
                    "موبایل مشترک": item?.mobile,
                    "ساعت درخواست": yyyymmdd(item?.reqTime) + " " + hhmmss(item?.reqTime),
                    "ساعت رزرو": yyyymmdd(item?.reserveTime) + " " + hhmmss(item?.reserveTime),
                    "مبدا": item?.oAddress,
                    "موقعیت مبدا": item?.oLat + ',' + item?.oLng,
                    "ایستگاه مبدا": item?.ostCode,
                    "مقصد": item?.d1Address,
                    "موقعیت مقصد": item?.d1Lat + ',' + item?.d1Lng,
                    "ایستگاه مقصد": item?.d1stCode,
                    "تعداد نفرات همراه": item?.escortCount,
                    "بازگشت به مبدا": item?.isBackToOrigin ? 'دارد' : '',
                    "بار اضافه": item?.isMoreLoad ? 'دارد' : '',
                    "نفر اضافه": item?.isMorePeople ? 'دارد' : '',
                    "توقف": item?.stopTime,
                    "وضعیت": item?.statusStr,
                    "دلیل سفر": item?.tripReasonStr,
                    "(ریال)هزینه سفر": item?.price,
                    "کد راننده": item?.driverCode,
                    "نام راننده": item?.driverName,
                    "همراه راننده": item?.driverPhone

                }));
                output.excelResponse(req, res, ee)
            } else {
                output.response(req, res, result)
            }
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })



router.post('/trip/reserve',
    (req, res) => {
        db.acceptReserveTrip(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.delete('/trip/reserve',
    (req, res) => {
        db.cancelReserve(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.post('/trip/free',
    (req, res) => {
        db.sendTripFreeAlarm(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.post('/trip/referral',
    (req, res) => {
        db.referral2Driver(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/trip/copy',
    (req, res) => {
        db.tripCopy(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/driver/check',
    (req, res) => {
        db.driverCheck(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/trip/assign',
    (req, res) => {
        db.tripAssignDriver(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, err, err)
        })
    })


router.get('/station/turn',
    (req, res) => {
        Promise.resolve(db.getStationTurns(req.body)).then(result => {
            output.response(req, res, result)
        }).catch(err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.put('/station/turn',
    (req, res) => {
        db.changeStTurn(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.delete('/station/turn',
    (req, res) => {
        db.removeStTurn(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.post('/station/turn',
    (req, res) => {
        db.add2St(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/station/details',
    (req, res) => {
        db.getStationDetails(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/station/check',
    (req, res) => {
        db.stationCheck(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/channel',
    (req, res) => {
        db.getChannel(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.delete('/trip/cancel',
    (req, res) => {
        db.tripCancelAccept(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.delete('/trip/cancel/by-voip',
    (req, res) => {
        var tripCode = req?.body?.tripCode
        voipDB.tripCode2PassengerMobile(tripCode, async (mobile) => {
            try {
                await axios({
                    url: `${process.env.VOIP_ADDRESS}/api/voip/customerServiceExpire/${mobile}/${tripCode}`,
                    method: 'GET',
                });
                output.response(req, res, { msg: ' لغو از طریق تماس در حال اجرا' })
            } catch (error) {
                output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
            }
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


router.post('/trip/cancel',
    (req, res) => {
        db.tripCancelReject(req.body, result => {
            output.response(req, res, result)
        }, (err, fullErr) => {
            output.error(req, res, err, fullErr)
        })
    })
router.put('/driver/return2turn',
    (req, res) => {
        db.return2turn(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/subscribers',
    (req, res) => {
        db.getSubscribers(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/stations',
    (req, res) => {
        db.getStations(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.put('/stations',
    (req, res) => {
        db.updateStations(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خ1طایی در پردازش داده ها رخ داده است', err)
        })
    })
router.delete('/stations',
    (req, res) => {
        db.deleteStation(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/line/type',
    (req, res) => {
        db.getLineTypes(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/line/check',
    (req, res) => {
        db.lineCheck(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/line',
    (req, res) => {
        db.getLines(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.put('/line',
    (req, res) => {
        db.updateLine(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.delete('/line',
    (req, res) => {
        db.deleteLine(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/survey/options',
    (req, res) => {
        db.getSurveyOptions(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.put('/survey/options',
    (req, res) => {
        db.addSurveyOptions(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.delete('/survey/options',
    (req, res) => {
        db.deleteSurveyOptions(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/car/type',
    (req, res) => {
        db.getCarType(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.post('/car/type',
    (req, res) => {
        db.addCarType(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.put('/car/type',
    (req, res) => {
        db.updateCarType(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.delete('/car/type',
    (req, res) => {
        db.deleteCarType(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/car/class',
    (req, res) => {
        db.getCarClass(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/complaint/type',
    (req, res) => {
        db.getComplaintTypes(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/setting/db-period',
    (req, res) => {
        db.getPeriodDB(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/setting/driver',
    (req, res) => {
        db.getSettingDriver(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.put('/setting/driver',
    (req, res) => {
        db.updateSettingDriver(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/setting/operator',
    (req, res) => {
        db.getSettingOperator(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.put('/setting/operator',
    (req, res) => {
        db.updateSettingOperator(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/setting/trip-manage',
    (req, res) => {
        db.getSettingTripManage(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.put('/setting/trip-manage',
    (req, res) => {
        db.updateSettingTripManage(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.put('/setting/auto-free-trip',
    (req, res) => {
        db.updateSettingAutoFreeTrip(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/setting/tariff/v2',
    (req, res) => {
        db.getSettingTariffV2(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/setting/tariff/params',
    (req, res) => {
        db.getSettingTariffParamsV2(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/setting/tariff/conditions',
    (req, res) => {
        db.getSettingTariffConditionsV2(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.post('/setting/tariff/v2',
    (req, res) => {
        db.addSettingTariffV2(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.put('/setting/tariff/v2',
    (req, res) => {
        db.updateSettingTariffV2(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/setting/tariff/v3',
    (req, res) => {
        db.getSettingTariffV3(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.put('/setting/tariff/v3',
    (req, res) => {
        db.updateSettingTariffV3(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.delete('/setting/tariff/v3',
    (req, res) => {
        db.archiveSettingTariffV2(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.post('/search-address', searchAddress)

router.delete('/setting/tariff/v2',
    (req, res) => {
        db.archiveSettingTariffV2(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/setting/tariff',
    (req, res) => {
        db.getSettingTariff(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.post('/setting/tariff',
    (req, res) => {
        db.addSettingTariff(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.put('/setting/tariff',
    (req, res) => {
        db.updateSettingTariff(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.delete('/setting/tariff',
    (req, res) => {
        db.archiveSettingTariff(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })






router.get('/financial/driver-payment',
    (req, res) => {
        db.getDriverPayment(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.post('/financial/driver-payment',
    (req, res) => {
        db.addDriverPayment(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.delete('/financial',
    (req, res) => {
        db.deleteFinancialDoc(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/financial/payment2driver',
    (req, res) => {
        db.getPayment2Driver(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.post('/financial/payment2driver',
    (req, res) => {
        db.addPayment2Driver(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/driver/balance',
    (req, res) => {
        db.getDriverBalance(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.delete('/driver/sign-out',
    (req, res) => {
        db.driverSignOut(req.body, result => {

            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/physical-action',
    (req, res) => {
        db.getPhysicalAction(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.post('/restart-mssql',
    (req, res) => {
        var url = process.env.NGINX_LOCAL_PATH + '/mssql/Server/RestartSql'

        axios.post(
            url,
            null,
            {
                headers: {
                    "Content-Type": "application/x-www-form-urlencoded"
                }
            }
        ).then(data => {
            output.response(req, res, data.data);
        }).catch(err => {
            output.error(req, res, err);
        });
    })

router.post('/physical-action',
    (req, res) => {
        db.addPhysicalAction(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.delete('/physical-action',
    (req, res) => {
        db.deletePhysicalAction(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })


router.get('/news',
    (req, res) => {
        db.getNews(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.post('/news',
    (req, res) => {
        db.addNews(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.put('/news',
    (req, res) => {
        db.updateNews(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.delete('/news',
    (req, res) => {
        db.deleteNews(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/map/loc2add',
    (req, res) => {
        geography.location2Address(req.body.lat, req.body.lng, (result, lat, lng) => {

            var finalResult = {
                address: result,
                lat: parseFloat(req.body.lat),
                lng: parseFloat(req.body.lng),
                latOnRoad: parseFloat(lat),
                lngOnRoad: parseFloat(lng)
            }
            output.response(req, res, finalResult)
        }, error => {
            var finalResult = {
                address: '',
                lat: parseFloat(req.body.lat),
                lng: parseFloat(req.body.lng),
                latOnRoad: null,
                lngOnRoad: null
            }
            output.response(req, res, finalResult)
        })
    })

router.get('/map/search',
    (req, res) => {
        if (req?.body?.calcPriceByRouting == 1) {
            geography.searchAddress(req.body.lat, req.body.lng, req.body.term, req?.body?.city, result => {
                output.response(req, res, result)
            }, error => {
                output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
            })
        } else {
            db.searchOffline(req.body, result => {
                output.response(req, res, result)
            }, error => {
                output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
            })
        }
    })

router.get('/shift/group',
    (req, res) => {
        db.getShiftGroups(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })

    })

router.post('/shift/group',
    (req, res) => {
        db.addShiftGroup(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })

    })
router.put('/shift/group',
    (req, res) => {
        db.updateShiftGroup(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })

    })
router.delete('/shift/group',
    (req, res) => {
        db.deleteShiftGroup(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })

    })

router.get('/shift/group/member',
    (req, res) => {
        db.getShiftGroupMembers(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })

router.put('/shift/group/member',
    (req, res) => {
        db.updateShiftGroupMember(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })

router.get('/shift/pattern',
    (req, res) => {
        db.getShiftPattern(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })

    })
router.post('/shift/pattern',
    (req, res) => {
        db.addShiftPattern(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.delete('/shift/pattern',
    (req, res) => {
        db.deleteShiftPattern(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.post('/shift/release',
    (req, res) => {
        db.releaseShiftPattern(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })


router.get('/shift/preview',
    (req, res) => {
        db.getShiftPreview(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })

    })


router.post('/shift/report',
    async (req, res) => {
        if (req.body.offset == -1) {
            output.excelResponsePaged(req, res, req.body, db.getShiftReport)
        } else {
            var pageSize = 100
            var offset = req.body?.offset / pageSize;
            var v1 = req.body?.offset % pageSize;
            if (v1 > 0)
                offset = offset + 1
            var result = await db.getShiftReport(offset, pageSize, false, req.body)
            output.response(req, res, result)
        }
    })



router.get('/shift',
    (req, res) => {
        db.getShifts(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })

    })

router.delete('/shift',
    (req, res) => {
        db.deleteShift(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })

    })
router.put('/shift',
    (req, res) => {
        db.updateShift(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.post('/shift',
    (req, res) => {
        db.addShift(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })



router.get('/report/trip/feedback',
    async (req, res) => {
        if (req.body.offset == -1) {
            output.excelResponsePaged(req, res, req.body, feedbackReports)
        } else {
            var pageSize = 100
            var offset = req.body?.offset / pageSize;
            var v1 = req.body?.offset % pageSize;
            if (v1 > 0)
                offset = offset + 1
            var result = await feedbackReports(offset, pageSize, false, req.body)
            output.response(req, res, result)
        }
    })
router.get('/report/trip/feedback/result',
    async (req, res) => {
        try {
            var result = await feedbackReportsResult(req?.body?.feedbackCode)
            output.response(req, res, result)
        } catch (e) {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', e)
        }
    })

router.get('/feedback/rating-items',
    async (req, res) => {
        try {
            var result = await getRatingitems(req?.body)
            output.response(req, res, result)
        } catch (e) {
            console.log(e)
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', e)
        }
    })

router.get('/point-io/turn',
    (req, res) => {
        db.pointIOTurnView(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })

    })
router.delete('/point-io/turn',
    (req, res) => {
        db.pointIORemoveStTurn(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })

    })
router.get('/point-io/basic',
    (req, res) => {
        db.pointIOBasicInfo(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })

    })
router.post('/point-io/driver2st',
    (req, res) => {
        db.pointIODriver2St(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })

router.get('/point-io/print',
    (req, res) => {
        const params = { ...req.body };
        db.pointIOPrint(params, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.put('/point-io/RFID',
    (req, res) => {
        db.pointIOUpdateRFID(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })

router.get('/point-io/last20trip',
    (req, res) => {
        db.getLast20Trip(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })

router.get('/point-io/frequent-address',
    (req, res) => {
        db.getFrequentAddress(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })

router.post('/point-io/frequent-address',
    (req, res) => {
        db.addFrequentAddress(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })

router.delete('/point-io/frequent-address',
    (req, res) => {
        db.deleteFrequentAddress(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.post('/point-io/trip',
    (req, res) => {
        db.pointIOTripInsert(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.delete('/point-io/trip',
    (req, res) => {
        db.pointIOTripCancel(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.get('/point-io/authentication',
    (req, res) => {
        db.pointIOAuthentication(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.get('/point-io/verify',
    (req, res) => {
        db.pointIOVerify(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })


router.get('/weather-condition',
    (req, res) => {
        db.getWeatherCondition(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })


router.post('/weather-condition',
    body('fromStCode').notEmpty().withMessage("از ایستگاه وارد نشده است"),
    body('toStCode').notEmpty().withMessage("تا ایستگاه وارد نشده است"),
    body('startTime').notEmpty().withMessage("زمان شروع وارد نشده است"),
    body('desc').notEmpty().withMessage("توضیحات وارد نشده است"),
    body('grade').notEmpty().withMessage("درجه وارد نشده است"),
    output.validationError,

    (req, res) => {
        db.addWeatherCondition(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })

router.put('/weather-condition',
    (req, res) => {
        db.archiveWeatherCondition(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })

router.post('/calc-price',
    (req, res) => {
        db.calcPriceWithDistance(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })

    })
router.put('/trip/uncancel',
    (req, res) => {
        db.uncancelTrip(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })

    })

router.get('/trip',
    async (req, res) => {
        if (req.body.offset == -1) {
            output.excelResponsePaged(req, res, req.body, db.tripSearch)
        } else {
            var pageSize = 100
            var offset = req.body?.offset / pageSize;
            var v1 = req.body?.offset % pageSize;
            if (v1 > 0)
                offset = offset + 1
            var result = await db.tripSearch(offset, pageSize, false, req.body)
            output.response(req, res, result)
        }
    })

router.get('/trip-summary',
    async (req, res) => {
        if (req.body.offset == -1) {
            output.excelResponsePaged(req, res, req.body, db.tripSummary)
        } else {
            var pageSize = 100
            var offset = req.body?.offset / pageSize;
            var v1 = req.body?.offset % pageSize;
            if (v1 > 0)
                offset = offset + 1
            var result = await db.tripSummary(offset, pageSize, false, req.body)
            output.response(req, res, result)
        }
    })

router.get('/report/calls',

    async (req, res) => {
        if (req.body.offset == -1) {
            output.excelResponsePaged(req, res, req.body, db.getReportCalls)
        } else {
            var pageSize = 100
            var offset = req.body?.offset / pageSize;
            var v1 = req.body?.offset % pageSize;
            if (v1 > 0)
                offset = offset + 1
            var result = await db.getReportCalls(offset, pageSize, false, req.body)
            output.response(req, res, result)
        }
    })

router.get('/report/complaints',
    async (req, res) => {
        if (req.body.offset == -1) {
            output.excelResponsePaged(req, res, req.body, db.getComplaints)
        } else {
            var pageSize = 100
            var offset = req.body?.offset / pageSize;
            var v1 = req.body?.offset % pageSize;
            if (v1 > 0)
                offset = offset + 1
            var result = await db.getComplaints(offset, pageSize, false, req.body)
            output.response(req, res, result)
        }
    })

router.get('/user/report/login',
    async (req, res) => {
        const params = { userCode: req?.body?.userCode }
        try {
            const result = await userReportLogin(params)
            output.response(req, res, result)
        } catch (error) {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        }
    })

router.get('/user/report/status',
    async (req, res) => {
        const params = { userCode: req?.body?.userCode }
        try {
            const result = await userReportStatus(params)
            output.response(req, res, result)
        } catch (error) {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        }
    })

router.get('/trip/details',
    (req, res) => {
        db.tripDetails(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.get('/trip/price-details',
    (req, res) => {
        db.getTripPriceDetails(req.body, result => {
            output.response(req, res, result)

        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.get('/car-line/history',
    (req, res) => {
        db.getCarLineHistory(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.get('/def-msg',
    (req, res) => {
        db.getDefMsgs(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.post('/def-msg',
    (req, res) => {
        db.addDefMsgs(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.delete('/def-msg',
    (req, res) => {
        db.deleteDefMsgs(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.get('/trip/status-list',
    (req, res) => {
        db.getTripStatusList(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.get('/car-drivers/history',
    (req, res) => {
        db.getCarDriversHistory(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })

router.get('/company',
    (req, res) => {
        db.getCompanies(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.put('/company',
    (req, res) => {
        db.updateCompany(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.delete('/company',
    (req, res) => {
        db.archiveCompany(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })
router.post('/company',
    (req, res) => {
        db.addCompany(req.body, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })

router.get('/messenger/room',
    (req, res) => {
        coreDB.getChatRoomList(req?.body?.userCode, 'panel', req?.body?.searchTerm, result => {
            output.response(req, res, result)
        }, error => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
        })
    })

router.get('/messenger/chat',
    (req, res) => {
        coreDB.getMessagesRoom(req?.body?.roomCode,
            0,
            'panel',
            req?.body?.lastMsgNum
            , result => {
                output.response(req, res, result)
            }, error => {
                output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
            })
    })

router.post('/messenger/chat',
    (req, res) => {
        coreDB.sendMessage2Room(req?.body?.roomCode
            , 0
            , req?.body?.msg
            , 'panel', result => {
                output.response(req, res, result)
            }, error => {
                output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
            })
    })

router.post('/messenger/room',
    (req, res) => {
        coreDB.createDriverSupportRoom(req?.body?.userCode
            , req?.body?.driverCode
            , req?.body?.smartCode
            , req?.body?.lineCode
            , 'panel', result => {
                output.response(req, res, result)
            }, error => {
                output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', error)
            })
    })


router.get('/trip/accessibility',
    (req, res) => {
        operatorDB.getOperatorAccessibility(req.body?.tariffCode, req?.body?.classCode, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.get('/accessibility',
    async (req, res) => {
        const accessibilties = await accessibilities()
        output.response(req, res, accessibilties)


    })
router.delete('/accessibility',
    async (req, res) => {
        const accessibilties = await accessibilitesDelete(req.body)
        output.response(req, res, { status: true, msg: 'با موفقیت حذف شد' })


    })
router.put('/accessibility',
    async (req, res) => {
        const accessibilties = await accessibilitesUpdate(req.body)
        output.response(req, res, { status: true, msg: 'با موفقیت ویرایش شد' })


    })
router.post('/accessibility',
    async (req, res) => {
        const accessibilties = await accessibilitesInsert(req.body)
        output.response(req, res, { status: true, msg: 'با موفقیت افزوده شد' })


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
    output.validationError,
    (req, res, next) => {
        var params = { ...req.body, opCode: req.body._userCode }
        req.body = params
        next();
    },
    editTripHandler)

router.put('/accessibility',
    (req, res) => {

        driverDB.updateAccessibility(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })




router.get('/stations/v2',
    (req, res) => {
        db.getStationsV2(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })
router.put('/stations/v2',
    (req, res) => {
        db.updateStationsV2(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.delete('/stations/v2',
    (req, res) => {
        db.deleteStationV2(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
        })
    })

router.get('/station/check/v2',
    (req, res) => {
        db.stationCheckV2(req.body, result => {
            output.response(req, res, result)
        }, (err) => {
            output.error(req, res, 'خطایی در پردازش داده ها رخ داده است', err)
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
            output.response(req, res, { address: result.data })
        }).catch(err => {
            output.error(req, res, "err", err)
        })
    })
router.get('/queues',
    async (req, res) => {
        try {
            var date = await db.getQueueList()
            output.response(req, res, date)
        } catch (e) {
            output.error(req, res, "خطای در دریافت اطلاعات رخ داد ", e?.message)

        }
    })
module.exports = router;