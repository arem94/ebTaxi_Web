
const proxy = require('../../config/proxy');

const axios = require('axios');

function sendSmsVerify(verifyCode, receptor, hashCode) {
    var url = `https://api.kavenegar.com/v1/${process.env.KAVEH_API_KEY}/verify/lookup.json`;
    var params = {
        params: {
            receptor: receptor,
            token: verifyCode,
            token2: hashCode,
            template: 'verify'
        },
        proxy: proxy.proxy()

    };
    console.log("verify send = " + JSON.stringify(params));

    axios.get(url, params)
        .then(data => {
            console.log("message send = ", data?.data);
        }).catch(err => {
            console.log("error = ", err);
            console.log(verifyCode, receptor, hashCode)

        });
}

function sendSmsVerify_S(verifyCode, receptor, hashCode) {
    sendMessage("کد تایید : " + verifyCode + "\n " + (hashCode ? hashCode : ""), receptor)
}

function sendTemplate(template, token1, token2, token3, token10, token20, receptor) {

    var url = `https://api.kavenegar.com/v1/${process.env.KAVEH_API_KEY}/verify/lookup.json`;
    var params = {
        params: {
            receptor: receptor,
            token: token1,
            token2: token2,
            token3: token3,
            token10: token10,
            token20: token20,
            template: template
        },
        proxy: proxy.proxy()

    };

    console.log("templete send = " + JSON.stringify(params));
    axios.get(url, params)
        .then(data => {
            console.log("message send = ", data?.data);
        }).catch(err => {
            console.log("error = ", err);
            console.log(template, token1, token2, token3, token20, receptor)

        });
}
function sendMessage(message, receptor) {
    var url = `https://api.kavenegar.com/v1/${process.env.KAVEH_API_KEY}/sms/send.json`;
    var params = {
        params: {
            sender: process.env.SMS_PANEL_LINE,
            receptor: receptor,
            message: message
        },
        proxy: proxy.proxy()

    };
    console.log("msg send = " + JSON.stringify(params));

    axios.get(url, params)
        .then(data => {
            console.log("message send = ", data?.data);
        }).catch(err => {
            console.log("error = ", err);
            console.log(receptor, message)
        });
}

module.exports = {
    sendSmsVerify: sendSmsVerify,
    sendSmsVerify_S: sendSmsVerify_S,
    sendMessage: sendMessage,
    sendTemplate: sendTemplate
}


