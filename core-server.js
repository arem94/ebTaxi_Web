// const sql = require("./config/mssql");
const path = require('path');
const rootPath = __dirname;

require('dotenv').config({
    path: path.join(rootPath, '.env'),
    override: true
});





const moduleAlias = require('module-alias');
moduleAlias.addAlias('@', rootPath);

const axios = require("axios");
const sql = require("./config/mssql");

// global.path = require('./config/path');
var coreDB = require('./controller/db/core');
const panelDB = require('./controller/db/panel');
const { sendMessage } = require('./controller/sms');
const voip = require('./controller/voip');
const sendCustomerMessage = require("./socketIO/sendCustomerMessage");
const sendDriverMessage = require("./socketIO/sendDriverMessage");
// var axios = require('axios')
// sql((pool) => {

// 
const express = require("express");
const { driverAcceptNotify } = require('./controller/db/driversV3');
const log = require('./helper/log');
const { getCallNotifyOpShortageList } = require('./controller/db/voip');
const { editTripHandler } = require('./controller/db/trip');
const app = express()
const port = process.env.PORT_CORE

let server;

async function startBackgroundJobs() {
    try {
        await require('./socketIO').start(server);
    } catch (err) {
        log.red("Socket.IO startup failed:", err);
    }

    setInterval(() => {
        handleNotification();
    }, 5 * 1000);

    let autoAcceptFetching = false;

    setInterval(() => {
        if (autoAcceptFetching) return;

        autoAcceptFetching = true;

        coreDB.getAutoAcceptList(null, (drvTripList) => {
            autoAcceptFetching = false;

            drvTripList?.forEach(item => {
                panelDB.tripAssignDriver(item, () => { }, () => { });
            });
        }, (err) => {
            autoAcceptFetching = false;
            if (err) log.red("Auto accept polling failed:", err);
        });
    }, 2 * 1000);

    setInterval(() => {
        handleSms();
    }, 30 * 1000);

    setInterval(() => {
        getTripNotifyWaiting();
    }, 60 * 1000);

    setInterval(() => {
        updateQuqueMembersInfo();
    }, 60 * 1000);

    setInterval(() => {
        outputCall();
    }, 60 * 1000);
}

sql().then(() => {
    server = app.listen(port, () => {
        console.log(`server start listening on : ${port}`);
    });

    startBackgroundJobs().catch(err => {
        log.red("Core background startup failed:", err);
    });
}).catch(err => {
    log.red("Core server startup failed because SQL initialization failed:", err);
    process.exit(1);
});

async function updateQuqueMembersInfo() {
    try {
        var QueueMembersInfo = await voip.getQueueMemberInfo()

        if (QueueMembersInfo.length > 0) {
            var activeOpCount = QueueMembersInfo[0].filter(item => item.isAvailable).length
            getCallNotifyOpShortageList(activeOpCount, result => {
                log.green("try call list Shortage op count : ", result.length)

                result.map(op => {
                    log.blue("call list Shortage op : ", op.mobile)
                    voip.callIVR(op.mobile, voip.LOGON_REQ, null)
                })

            }, err => {
                console.log(err)
            })
        } else {
            console.log("Not Find Any Queue")
        }
    } catch (e) {
        console.log(e)
    }
}

function handleSms() {
    coreDB.getSmsList((msgs) => {
        msgs?.forEach(msg => {
            console.log(msg)
            sendMessage(msg.msgText, msg.receiver);
        });
    }, (err) => {
    })
}

function outputCall() {
    coreDB.getOutputCallList((listCall) => {
        listCall?.forEach(item => {
            voip.callIVR(item?.phoneNumber, item?.ivrName, null)
        });
    }, (err) => {
    })
}

function getTripNotifyWaiting() {
    coreDB.getTripNotifyWaiting((trips) => {
        trips?.forEach(v => {
            driverAcceptNotify(v?.tripCode)
        });
    }, (err) => {
    })
}
function getTripRefresh() {
    coreDB.getTripNotifyWaiting((trips) => {

        editTripHandler()
        trips?.forEach(v => {

            driverAcceptNotify(v?.tripCode)
        });
    }, (err) => {
    })
}


function handleNotification() {
    coreDB.getDriverMessageNotSend(null, (msgs) => {
        try {
            console.log('try Send Message to Driver count : ', msgs?.length)
        } catch (e) {
            console.log('try Send Message to Driver error', e)
        }
        msgs?.forEach(msg => {
            sendDriverMessage(msg?.receiver, msg?.msgText, msg?.msgId);
        });
    }, (err) => {
        console.log('try Send Message to Driver error', err)
    })



    coreDB.getCustomerMessageNotSend(null, (msgs) => {
        msgs?.forEach(msg => {
            sendCustomerMessage(msg?.receiver, msg?.msgText, msg?.msgId);
            // axios.post("http://localhost:8081/internal/api/push/customer", {
            //     receiver: msg.receiver,
            //     msgText: msg.msgText,
            //     msgId: msg.msgId
            // })
        });
    }, (err) => {
    })
}

