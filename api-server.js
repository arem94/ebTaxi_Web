const path = require('path');
const rootPath = __dirname;

require('dotenv').config({
    path: path.join(rootPath, '.env'),
    override: true
});


const moduleAlias = require('module-alias');
moduleAlias.addAlias('@', rootPath);


const sql = require("./config/mssql");
const bodyParser = require('body-parser')
const express = require("express");


const { apiReference } = require('@scalar/express-api-reference');


const openapiSpecification = require('./docs/openapi');


const app = express()

const cors = require('cors');
const routes = require('./routes');


var pjson = require('./package.json');
const migrateSQL = require("./scripts/migrateSQL");

var dns = require('dns');
dns.setDefaultResultOrder("ipv4first");

const basicAuth = require('express-basic-auth');

const myAuthorizer = (username, password) => {
    const userMatches = basicAuth.safeCompare(username, 'admin');
    const passwordMatches = basicAuth.safeCompare(password, 'erfani@n');
    return userMatches & passwordMatches;
};


pjson.versionCode = 2



// Set '' to config path to avoid middleware serving the html page (path must be a string not equal to the wanted route)
app.use(
    '/docs',
    apiReference({
        spec: {
            content: openapiSpecification
        }
    })
);
app.use((req, res, next) => {

    const startTime = process.hrtime();
    res.on('finish', () => {

        // console.log(req?.userInfo?.moreInfo?.driverCode, req?.userInfo?.moreInfo?.carCode, req?.userInfo?.moreInfo?.smartCode)
        const totalTime = process.hrtime(startTime);
        const totalTimeInMs = totalTime[0] * 1000 + totalTime[1] / 1e6;
        if (totalTimeInMs > 5000)
            try {
                console.log(req?.userInfo?.moreInfo?.driverCode, req?.userInfo?.moreInfo?.carCode, req?.userInfo?.moreInfo?.smartCode)
                log.red('response is Slowly ====>', req.originalUrl, totalTimeInMs)
            } catch (e) {

            }
        // else
        //     log.cyan('=============>', req.baseUrl, totalTimeInMs)
    });

    next();
})

//use this in reactJS 
app.use(cors());

//config sql 
sql();

const port = process.env.PORT

// parse application/x-www-form-urlencoded
app.use((req, res, next) => {
    if (req.headers['content-length'] > 500)
        console.log('Incoming request size:', req.headers['content-length']);
    next();
});


// parse application/json
app.use(bodyParser.json({ limit: '20mb' }))
app.use(bodyParser.urlencoded({ limit: '20mb', extended: true }));

app.get('/api/update-scripts',
    basicAuth({
        authorizer: myAuthorizer,
        challenge: true
    }), (req, res) => {
        migrateSQL.migrateSQL();
        res.send("true")
    })


const { test, changeTripTariff, reProcessPrice, findTripByOldCode, tripScheduleUpdate } = require('./controller/db/trip');

app.get('/api/test', async (req, res) => {
    // var addresses = [
    //     {
    //         lat: 36.36196802960447,
    //         lng: 59.509727999468566

    //     },
    //     {
    //         lat: 36.33564948720459,
    //         lng: 59.52978692972707
    //     }
    // ]
    // var a = await neshan.direction_OSRM_NoTrafficAsync(addresses, true)
    // // var a = await axios.get("http://192.168.2.60:1001/geo/direction/36.36196802960447,59.509727999468566;36.33564948720459,59.52978692972707")
    // console.log(a)



    // direction_OSRM_NoTrafficAsync


    sendMessage('مشترک گرامي، از اينکه تجربه خوشايندي را با شبکه بيسيم 1830 داشته‌ايد و رضايت خود را با ما در ميان گذاشته‌ايد، صميمانه سپاسگزاريم. داشتن مشتريان ارزشمندي چون شما باعث افتخار ماست. بازخورد مثبت شما را به تاکسيران مربوطه منتقل کرده و از ايشان تقدير و تشکر خواهيم نمود.','09156193802')
    res.send("ssssssss")
})

const log = require("./helper/log");
const { tripAccept, driverAcceptNotify } = require('./controller/db/driversV3');
const { randomUUID } = require('crypto');
const { publishEventRedis } = require('./events/eventPublisher');
const { hourMin2Date, toLocalISOString, yyyymmddhhmm, hhmmCurrect, yyyymmdd } = require('./helper/dateHelper');
const neshan = require('./controller/geography/neshan');
const { default: axios } = require('axios');
const { sendMessage } = require('./controller/sms');

app.use('/', routes)

var server = app.listen(port, () => {
    console.log(`server start listening on : ${port}`)
});
