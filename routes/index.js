const express = require('express');
const validation = require('../helper/validation');
const ipHelper = require('../helper/ipHelper');
const router = express.Router();

const customerV3Public = require('./api/customers-V3/public');
const customerV3Private = require('./api/customers-V3/private');

const customerPublic = require('./api/customers/public');
const customerPrivate = require('./api/customers/private');

const opPublic = require('./api/operator/public');
const opPrivate = require('./api/operator/private');
const internal = require('./api/internal/public');

const driverPublicV3 = require('./api/drivers-V3/public');
const driverPrivateV3 = require('./api/drivers-V3/private');
const panelPrivate = require('./api/panel/private');
const panelpublic = require('./api/panel/public');
const businessPrivate = require('./api/business/private');
const businessPublic = require('./api/business/public');
const os = require('os');
const networkInterfaces = os.networkInterfaces();

const surveyPublic = require('./api/survey/public');
const credit = require('./api/credit');
const file = require('./api/files');
const static = require('./static');
const sms = require('../controller/sms');
const uaParser = require('ua-parser-js');
const authentication = require('../helper/authentication');
const log = require('../helper/log');
const voipPublic = require('./api/voip/public');
const voipPrivate = require('./api/voip/private');
const { accessError } = require('../helper/output');


router.use((req, res, next) => {
  try {
    res?.removeHeader('Transfer-Encoding');
    res?.removeHeader('X-Powered-By');
    res?.removeHeader('Server');
  } catch (e) {
  }
  req.ipv4 = req.headers['x-forwarded-for'] || req.socket.remoteAddress
  req.ua = uaParser(req.headers['user-agent']);
  req.at = req.headers['x-auth-token'];
  req.rt = req.headers['refresh-token'];


  // console.log(req.originalUrl)
  next()
})
router.get('/api/myip', async (req, res) => {
  res.send(
    "\n your IP : " + req.ipv4 + "\n\n"
  )
})
/**
 * @swagger
 * tags:
 *  - name: Driver-Public
 *    description: list of public driver api
 *  - name: Customer-Public
 *    description: list of public customer api
 *  - name: Customer-Private
 *    description: list of private customer api
 */
router.use('/api/operator/public', opPublic)
router.use('/api/operator/private', validation.isValid, opPrivate)
router.use('/api/customer/v3/public', customerV3Public)
router.use('/api/customer/v3/', customerV3Public)
router.use('/api/customer/v3/private', authentication.isTrueAccessToken(process.env.CUSTOMER_AT_TTL_S), customerV3Private)

router.use('/api/customer/public', customerPublic)
router.use('/api/customer/', customerPublic)
router.use('/api/customer/private', authentication.isTrueAccessToken(process.env.CUSTOMER_AT_TTL_S), customerPrivate)


router.use('/api/driver/v3', driverPublicV3)
router.use('/api/driver/v3/private', authentication.isTrueAccessToken(process.env.DRIVER_AT_TTL_S), driverPrivateV3)


//deprecate
//router.use('/AR922683182EM-IR/filio/', file)
router.use('/api/filio', file)
router.use('/api/survey/public', surveyPublic)
router.use('/api/panel', panelpublic)
router.use('/api/panel/private', (req, res, next) => {
  try {
    res.setHeader(
      'Cache-Control',
      'no-store, no-cache, must-revalidate, private'
    );
    res.setHeader('Pragma', 'no-cache');
    res.setHeader('Expires', '0');
  } catch (e) {

  }
  next()
}, authentication.isTrueAccessToken(process.env.PANEL_AT_TTL_S), panelPrivate)
router.use('/api/business', businessPublic)
router.use('/api/business/private', authentication.isTrueAccessToken(process.env.PANEL_AT_TTL_S), businessPrivate)

router.use('/api/credit', credit)
router.use('/api/voip', voipPublic)

router.use('/internal/api/voip', voipPrivate)
router.use('/internal/api', internal)

//static
router.use('/', static)

module.exports = router