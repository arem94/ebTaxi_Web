


const { default: axios } = require('axios');

function requestToken(amount, redirectUrl, mobile, resNum, merchantID, callBack, error) {
    var url = "https://sep.shaparak.ir/onlinepg/onlinepg";
    var params = {
        action: 'token',
        Amount: amount,
        TerminalId: merchantID,
        ResNum: resNum,
        CellNumber: mobile,
        RedirectUrl: redirectUrl
    }

    axios.post(url, params).then(res => {
        if (res?.data?.status == -1) {
            error(res?.data)
            return;
        } else {
            var token = res?.data?.token
            var redirectUrl = res?.headers['x-ipg-url']
            callBack({token,redirectUrl})
        }
    }).catch(err => {
        error(err);
    })
}
function checkRefNum(refNum, merchantId, callBack, error) {
    var url = "https://sep.shaparak.ir/verifyTxnRandomSessionkey/ipg/VerifyTransaction"
    var params = { RefNum: refNum, TerminalNumber: merchantId };
    axios.post(url, params).then(res => {

        if (res?.data?.ResultCode == 0) {
            callBack()
        } else {
            error(res?.data?.ResultDescription, value);
        }
    }).catch(err => {
        error(err);
    })

}

module.exports = {
    requestToken: requestToken,
    checkRefNum: checkRefNum
}

