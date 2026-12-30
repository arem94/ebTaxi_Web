const express = require('express');
const router = express.Router();
const { body, query, validationResult } = require('express-validator');
const { authenticate } = require('passport');
const basic = require('../../../config/basic');
const coreDB = require('../../../controller/db/core');

const db = require('../../../controller/db/customersV3')
const geography = require('../../../controller/geography');
const authentication = require('../../../helper/authentication');
const log = require('../../../helper/log');
const output = require('../../../helper/output');
const { default: axios } = require('axios');
const { addAndProcessTrip, publishTrip, getTripRedis, cancelTrip, KEY_APP } = require('../../../controller/db/trip');
const { fa2En } = require('../../../helper/numberHelper');


router.use('/{*splat}', (req, res, next) => {
    basic.currentUser = req.userInfo.moreInfo
    if (req.userInfo.userAgent.ua.includes('dart')) {
        // Native App
        req.userInfo.agentType = 0
    } else {
        if (req.userInfo.moreInfo.priority == 0) {
            //Shareman
            req.userInfo.agentType = 1
        } else {
            //Web App
            req.userInfo.agentType = 2
        }
    }
    next()
})

router.get('/check-user', output.accessError,
    (req, res) => {
        db.checkUser(res, req.userInfo.moreInfo, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })
router.get('/def-msg', output.accessError,
    (req, res) => {
        db.getDefMsgs(result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/vehicle', output.accessError,
    // body('fields').notEmpty().withMessage("اطلاعات وارد نشده است"),
    query('lat').notEmpty().withMessage("lat is not send"),
    query('lng').notEmpty().withMessage("lng is not send"),
    output.validationError,
    (req, res) => {
        db.getNearVehicle(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.post('/calc-price', output.accessError,
    async (req, res) => {
        db.calcPriceWithDistance(req.userInfo.agentType, req.body, result => {
            output.response(req, res, result, result.status)
        }, err => {
            output.error200(req, res, err, err)
        })
    })

router.post('/calc-price-v4', output.accessError,
    async (req, res) => {
        var p = req.body
        var user = basic?.currentUser


        const params = {
            custTel: user.phoneNumber,
            custName: user.custName,
            opCode: 0,
            custMobile: user.phoneNumber,
            subscriptionCode: user.userCode,
            description: '',

            stopTimeSec: p.stopTime * 60,
            // gender,
            // accessibilities,
            // fareExtra,
            // fareAlternative,
            agentType: KEY_APP,
            tripCount: 1,
            // targetDriverCode,
            force: false,
            addresses: req.body.addresses.map(item => ({ lat: item?.lat, lng: item?.lng, fullAddress: fa2En(item.address), findAddress: fa2En(item.address) }))


        }

        try {
            await addAndProcessTrip(params, (level, result) => {
                console.log("NEW Trip INSERT result level : ", level)
                if (level == 3) {

                    var types = result?.availableTariffs.map(item => ({

                        tripTypeStr: item?.tariffName ?? '',
                        tripDesc: item?.tariffDesc ?? '',
                        tripTypeIcon: item?.tariffIconUrl ?? '',
                        price: item?.totalPrice,
                        priceStr: item?.priceStr,
                        tripTempId: result?.tripUUID + "|" + item?.tariffCode,

                        status: true,
                        priceDesc: item?.priceDesc,
                        tripType: 4,
                        scountCode: "",
                        tripTypeDesc: null,
                        moreLoadOption: false,
                        morePeopleOption: false,
                        disposalOption: false,
                        coolerOption: false,
                        driverSexOption: false,
                        extraFare: 0,
                        escortOption: false,
                        reserveOption: false,
                        tripReasonOption: false,
                        tripReasonForce: false,
                        backToOriginOption: false,
                        descOption: false,
                        stopOption: true,
                        justReserve: false,
                        maxDestCount: 2,
                        resMinStep: 30,

                    }))
                    var categories = {
                        id: 1,
                        name: 'سفر',
                        description: 'سرویس سفر ',
                        image: '',
                        forAnotherPersonOption: true,
                        maxDestinationsCount: 2,
                        types
                    }
                    return output.response(req, res, [categories])
                }
            })
        } catch (err) {
            console.log(err)
            return output.error200(req, res, err.message, err)
        }


        // db.calcPriceWithDistance(req.userInfo.agentType, req.body, result => {
        //     output.response(req, res, result, result.status)
        // }, err => {
        //     output.error200(req, res, err, err)
        // })
    })

router.get('/trip/direct-payment/transactions', output.accessError,
    (req, res) => {
        db.getDirectPaymentHistory(req.query, result => {
            output.response(req, res, result, result.status)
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

router.get('/discount-check', output.accessError,
    (req, res) => {
        output.error200(req, res, "این کد معتبر نمیباشد")
    })


router.get('/wallet', output.accessError,
    (req, res) => {
        db.getWalletInfo(req.query, result => {
            output.response(req, res, result, result.status)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


router.put('/pay-type', output.accessError,
    (req, res) => {
        db.changeTripPaymentType(req.body, result => {
            output.response(req, res, result.content, result.status)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })




router.put('/account', output.accessError,
    (req, res) => {
        db.updateAccount(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/trip/reasons', output.accessError,
    (req, res) => {
        db.getTripReasons(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })

    })


router.post('/trip-v4', output.accessError,
    async (req, res) => {
        try {
            var ids = req.body.reqId.split("|")
            const tripUUID = ids[0]
            const tariffCode = ids[1]

            await publishTrip(tripUUID, tariffCode, null, '', null,0)
            output.response(req, res, { status: true, uuid: tripUUID }, 1)

        } catch (err) {
            // console.log(err)
            return output.error200(req, res, err.message, err)

            // output.error(res, 'خطایی در پردازش داده ها رخ داده است', e, req)
        }
        // db.requestTrip(req.body, result => {
        //     output.response(req, res, result, result.status)
        // }, err => {
        // })
    })

router.post('/trip', output.accessError,
    (req, res) => {
        db.requestTrip(req.body, result => {
            output.response(req, res, result, result.status)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/map/search', output.accessError,
    (req, res) => {

        geography.searchAddress(req.query.lat, req.query.lng, req.query.term, req.query.city, result => {
            output.response(req, res, result)
        }, error => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', error, req)
        })
    })

router.get('/map/loc2add', output.accessError,
    (req, res) => {

        axios.get(process.env.MICROSERVICE_PATH + ":1001/geo/reverse", {
            params: {
                lat: parseFloat(req.query.lat),
                lng: parseFloat(req.query.lng),
                type: 'DB'
            }
        }).then(result => {
            output.response(req, res, {
                address: result.data,
                lat: parseFloat(req.query.lat),
                lng: parseFloat(req.query.lng),
                latOnRoad: parseFloat(req.query.lat),
                lngOnRoad: parseFloat(req.query.lng)
            })
        }).catch(err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


router.delete('/trip-v4', output.accessError,
    async (req, res) => {
        try {
            await cancelTrip(req.body.uuid)
            output.response(req, res, "result")
        } catch (e) {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', e, req)

        }

        // output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)

    })

router.delete('/trip', output.accessError,
    async (req, res) => {
        db.cancelTrip(req.body, result => {
            output.response(req, res, "result")
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


router.get('/trip-v4', output.accessError,
    async (req, res) => {
        db.getTripDetails(req.query.uuid, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/trip', output.accessError,
    async (req, res) => {

        const trip = await getTripRedis(req.query.uuid)
        console.log(req.query.uuid)
        db.getTripDetailsV4(trip, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })
router.get('/trip/category', output.accessError,
    (req, res) => {
        db.getTripCategoryAsync(req.query, basic?.currentUser, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })



router.get('/trip/my-trips', output.accessError,
    (req, res) => {
        db.getMyTrip(req.query, result => {
            output.response(req, res, result)
        }, err => {

            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


router.post('/trip/types', output.accessError,
    (req, res) => {
        db.getTripType(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


router.put('/trip', output.accessError,
    (req, res) => {
        db.editTrip(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.put('/trip-v4', output.accessError,
    (req, res) => {
        db.editTrip(req.body, result => {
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


router.post('/trip/rate', output.accessError,
    (req, res) => {
        db.ratingDriver(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.post('/trip/rate', output.accessError,
    (req, res) => {
        db.ratingDriver(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/trip/rate', output.accessError,
    (req, res) => {

        db.getRatingReason(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })



router.delete('/trip/reserve', output.accessError,
    (req, res) => {
        db.cancelTripReserve(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


router.get('/address/favorite', output.accessError,
    (req, res) => {
        db.getFavorite(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/address/recent', output.accessError,
    (req, res) => {
        db.getRecent(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.post('/address/favorite', output.accessError,
    (req, res) => {
        db.addFavorite(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.delete('/address/favorite', output.accessError,
    (req, res) => {
        db.removeFavorite(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })


router.put('/address/favorite', output.accessError,
    (req, res) => {
        db.updateFavorite(req.body, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })




router.get('/messages', output.accessError,
    (req, res) => {
        db.getMessage(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/trip/history', output.accessError,
    (req, res) => {
        db.getTripHistory(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })
router.get('/trip/active', output.accessError,
    (req, res) => {
        db.getTripActive(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/trip/details', output.accessError,
    query('uuid').notEmpty().withMessage("کد سفر ارسال نشده است"),
    output.validationError,
    (req, res) => {
        db.getTripDetails(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })



router.get('/additional-fare', output.accessError,
    query('uuid').notEmpty().withMessage("کد سفر ارسال نشده است"),
    output.validationError,
    (req, res) => {
        db.additionalFareList(req.query, result => {
            output.response(req, res, result)
        }, err => {
            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })
    })

router.get('/chat', output.accessError,
    (req, res) => {
        coreDB.getMessagesRoom(req.query.roomCode, basic.currentUser.userCode, 'customer', undefined, result => {
            output.response(req, res, result)
        }, (e, err) => {

            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })

    })


router.post('/chat', output.accessError,
    (req, res) => {
        basic.currentUser.userCode
        coreDB.sendMessage2Room(req.body.roomCode, basic.currentUser.userCode, req.body.msg, 'customer', result => {
            output.response(req, res, result)
        }, (e, err) => {

            output.error(res, 'خطایی در پردازش داده ها رخ داده است', err, req)
        })

    })



router.post('/chat', output.accessError,
    (req, res) => {
        basic.currentUser.userCode
        coreDB.sendMessage2Room(req.body.roomCode, basic.currentUser.userCode, req.body.msg, 'customer', result => {
            output.response(req, res, result)
        }, (e, err) => {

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



module.exports = router;