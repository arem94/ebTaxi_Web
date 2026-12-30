
const axios = require('axios');
const proxy = require('../../config/proxy');

function sendSmsVerify(verifyCode, receptor, hashCode) {
    sendMessage("کد تایید : " + verifyCode + "\n " + hashCode, receptor)

}

function sendMessage(message, receptor) {
    var url = `https://sms.3300.ir/api/wsSend.ashx`;
    var params = {
        username: process.env.SMS_PANEL_USERNAME,
        password: process.env.SMS_PANEL_PASSWORD,
        mobile: receptor,
        message: message,
        line: process.env.SMS_PANEL_LINE,
        type: 1
    }


    axios.post(url, params, {
        proxy: proxy.proxy()
    })
        .then(data => {
            console.log("message send = " , JSON.stringify(data?.data));
        }).catch(err => {
            console.log("error = " + err);
        });
}



module.exports = {
    sendSmsVerify: sendSmsVerify,
    sendMessage: sendMessage
}


