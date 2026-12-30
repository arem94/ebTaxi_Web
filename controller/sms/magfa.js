const axios = require('axios');
const proxy = require('../../config/proxy');

function sendSmsVerify(verifyCode, receptor, hashCode) {

    sendMessage("کد تایید : " + verifyCode + "\n " + hashCode, receptor)
}

function sendMessage1(message, receptor) {
    var url = `https://sms.magfa.com/api/http/sms/v1`;
    var params = {
        service: 'enqueue',
        username: 'sazmanfava',
        password: 'WAHfSGRUQQUPKTEN',
        to: receptor,
        text: message,
        from: 300006006,
        domain: 'mashhad_ct'
    }
    axios.get(url, { params: params }, {
        proxy: proxy.proxy()
    })
        .then(data => {
            console.log("message send = ", data.data);
        }).catch(err => {
            console.log("error = " + err);
        });
}

function sendMessage(message, receptor) {
    sendMessage2Bale(message, receptor)
    var url = `https://api.mashhad.ir/FavaMessagingTools/SMS_Magfa/Magfa/DirectHttpV2`;
    var params = {
        domain: "mashhad_ct",
        message: message,
        phoneNumber: process.env.SMS_PANEL_LINE,
        cellPhone: [
            receptor
        ]
    }


    var token = Buffer.from(`${process.env.SMS_PANEL_USERNAME}:${process.env.SMS_PANEL_PASSWORD}`).toString('base64');
    console.log(token, params, url)
    axios.post(url, params, {
        headers: { Authorization: `Basic ${token}` },
        proxy: proxy.proxy()
    })
        .then(data => {
            console.log("message send = ", data.data);
        }).catch(err => {
            console.log("error = " + err);
        });
}


function sendMessage2Bale(message, receptor) {
    console.log('bale params = ', message, receptor)
    var url = `https://login.mashhad.ir/api/Bale/sendMessage`;
    var params = { Mobile: receptor, Message: message }

    axios.post(url, params, {
        headers: {
            apiName: 'pmAp',
            apiSecret: 'F4778AF9E29B435E2FB2FE870BC6A92187A1B97A55327AAB98DA9D4526CFF0BB',
            requestTime: '1695038977'
        },
        proxy: proxy.proxy()
    })
        .then(data => {
            console.log("bale message send = ", data.data);
        }).catch(err => {
            console.log("bale error = " + err);
        });
}



module.exports = {
    sendSmsVerify: sendSmsVerify,
    sendMessage: sendMessage
}


