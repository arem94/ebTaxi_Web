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

const scriptsAdminUser = process.env.SCRIPTS_ADMIN_USER;
const scriptsAdminPassword = process.env.SCRIPTS_ADMIN_PASSWORD;

const myAuthorizer = (username, password) => {
    if (!scriptsAdminUser || !scriptsAdminPassword) {
        return false;
    }

    return basicAuth.safeCompare(username, scriptsAdminUser) &&
        basicAuth.safeCompare(password, scriptsAdminPassword);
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

app.post('/api/update-scripts',
    basicAuth({
        authorizer: myAuthorizer,
        challenge: true
    }),
    async (req, res) => {
        try {
            await migrateSQL.migrateSQL();
            res.send("true");
        } catch (err) {
            log.red("SQL migration failed:", err);
            res.status(500).send("SQL migration failed");
        }
    }
)


const { test, changeTripTariff, reProcessPrice, findTripByOldCode, tripScheduleUpdate } = require('./controller/db/trip');

const log = require("./helper/log");
const { tripAccept, driverAcceptNotify } = require('./controller/db/driversV3');
const { randomUUID } = require('crypto');
const { publishEventRedis } = require('./events/eventPublisher');
const { hourMin2Date, toLocalISOString, yyyymmddhhmm, hhmmCurrect, yyyymmdd } = require('./helper/dateHelper');
const neshan = require('./controller/geography/neshan');
const { default: axios } = require('axios');
const { sendMessage } = require('./controller/sms');

app.use('/', routes)

sql().then(() => {
    app.listen(port, () => {
        console.log(`server start listening on : ${port}`);
    });
}).catch(err => {
    log.red("API server startup failed because SQL initialization failed:", err);
    process.exit(1);
});
