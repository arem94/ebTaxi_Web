var jwt = require('jsonwebtoken');
const basic = require('../config/basic');
const output = require('./output');

function isValid(req, res, next) {

    var token = req.headers['x-auth-token'];
    
    jwt.verify(token, basic.secretKey, (err, decode) => {

        if (!err) {
            if (decode.version === 1) {
                basic.currentUser = decode
                next();
                return;
            } else {
                return output.unauthorizedError(req,res)
            }
        }
        return output.unauthorizedError(req,res)
    })
};

function genrateToken(user, success, error) {
    genrateToken(user,basic.userExpirAt , success, error);
}

function genrateToken(user,expireAt, success, error) {

    jwt.sign(
        { ...user, version: 1 }
        , basic.secretKey
        , { expiresIn: expireAt }
        , function (err, token) {
            if (err) {
                error(err);
            } else {
                success(token);
            }
        });
}

module.exports = {
    isValid: isValid,
    genrateToken: genrateToken
}