
const axios = require('axios');
const qs = require('qs');

let token = null
let tokenExpiry = null

async function getToken() {
    let data = qs.stringify({
        'grant_type': 'client_credentials'
    });
    // username : bRvXzZyPSXG5BXV81BGgYVpwfOYa
    // password : UOP6VirKyjQt7Xy9C4MTgH1SFsAa
    let config = {
        method: 'post',
        maxBodyLength: Infinity,
        url: 'https://api.isfahan.ir/apim/oauth2/token',
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
            'Authorization': 'Basic YlJ2WHpaeVBTWEc1QlhWODFCR2dZVnB3Zk9ZYTpVT1A2VmlyS3lqUXQ3WHk5QzRNVGdIMVNGc0Fh'
        },
        data: data
    };
    const response = await axios.request(config);
    token = response?.data?.access_token;
    // تنظیم زمان انقضای توکن بر اساس مدت زمان اعتبار داده شده
    tokenExpiry = new Date(new Date().getTime() + response?.data?.expires_in * 1000);
}

async function sendMessage(message, recipient) {
    // بررسی انقضای توکن و دریافت مجدد در صورت نیاز
    if (!token || new Date() >= tokenExpiry) {
        await getToken();
    }

    let apiKey = '4A62556B4B596F527232706F524D4B304433506249446768416E6679396575646E565144676C50326449493D'
    let sender = 10006000330033

    let config = {
        method: 'get',
        maxBodyLength: Infinity,
        url: encodeURI(`https://api.isfahan.ir/apim/services/t/fava.isf/kavenegar/1.0/v1/${apiKey}/sms/send.json?receptor=${recipient}&sender=${sender}&message=${message}`),
        headers: {
            Authorization: `Bearer ${token}`
        }
    };

    axios.request(config).then(data => {
        console.log("message send = ", JSON.stringify(data.data));
    }).catch(err => {
        console.log("error = " + JSON.stringify(err));
    });

}

function sendSmsVerify(verifyCode, receptor, hashCode) {
    sendMessage("کد تایید : " + verifyCode + "\n " + hashCode, receptor)
}


module.exports = {
    sendSmsVerify: sendSmsVerify,
    sendMessage: sendMessage
}

