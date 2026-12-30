var axios = require('axios');

var check = (challengeId,result) => {
    var data = JSON.stringify({
        "secret_key": process.env.RCAPTCHA_SECRET,
        "site_key": process.env.RCAPTCHA_SITE,
        "challenge_id": challengeId
    });

    var config = {
        method: 'post',
        url: 'https://api.arcaptcha.ir/arcaptcha/api/verify',
        headers: {
            'Content-Type': 'application/json'
        },
        data: data
    };
    return result(true)

    axios(config)
        .then(function (response) {
            result(response.data.success)
            console.log('captcha response : ',response.data.success);
        })
        .catch(function (error) {
            console.log(error);
            result('captcha error : ',error)

        });
}
module.exports = {
    check: check
}