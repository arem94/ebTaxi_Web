const log = require('../log');
const output = require('../output-V2');
const encrypt = require('./encrypt');
const client = require('./../../config/redis').connect2DB()

var VERSION = 1;

async function generateAccessToken(ipv4, userAgent, userId, moreInfo) {
    var key = 'AMIRREZA.ERFANIAN' + userAgent
    var generateTime = new Date().getTime()
    var info = {
        userId,
        ipv4,
        moreInfo,
        userAgent,
        generateTime,
        version: VERSION
    }
    info = JSON.stringify(info)
    var token = await encrypt.encryptText(info, key)
    return token;
}

const isTrueAccessToken = (AT_TTL_S) => {
    return async (req, res, next) => {
        var info = await accessTokenInfo(AT_TTL_S, req.at, req.ipv4, req.ua)
        if (!info) {
            return output.unauthorizedError(req, res)
        }
        req.userInfo = info;
        next()
    }
}
const accessTokenInfo = async (AT_TTL_S, at, ipv4, ua) => {

    //if not exist accessToken
    if (!at) {
        // token is not send
        log.red('====>', 'token is not send')
        return undefined;
    }

    var key = 'AMIRREZA.ERFANIAN' + ua
    var info = await encrypt.decryptText(at, key)
    //if wrong accessToken
    if (!info) {
        // wrong token
        log.red('====>', 'wrong token')
        log.red('====>', at)
        log.red('====>', ipv4)
        log.red('====>', ua)
        log.red('====>', info)
        return undefined;
    }

    try {
        info = JSON.parse(info);
    } catch (e) {
        // wrong token json
        log.red('====>', 'wrong token json')
        return undefined;
    }

    //if expire accessToken 
    if (info.generateTime + (AT_TTL_S * 1000) < new Date().getTime()) {
        // token is expire
        // log.red('====>', 'token is expire')
        return undefined;
    }
    return info;
}

async function addSession(AllowActiveSession, RT_TTL_S, ipv4, userAgent, userId, moreInfo, err = () => { }, res = () => { }, priority = 0, overflowLock = false) {
    //دریافت لیست جلسات فعال
    var refTokens = await client.keys(process.env.PORT + 'refreshToken:' + userId + ":*")

    //در صورتی که تعداد کاربران فعال محدود به یک نفر باشد
    //قبل از ایجاد دسترسی جدید تمام دسترسی های قبلی پاک میشود
    if (AllowActiveSession == 1) {
        refTokens.forEach(async rToken => {
            setTimeout(() => {
                client.del(rToken)
            }, 2000)
        });
    }

    //بررسی تعداد مجاز کلاینت های همزمان
    else if (refTokens.length >= AllowActiveSession) {
        //شرط بابت این که اخرین نشست فعال به صورت خودکار با ورود جدید پاک شود یا خطا ارسال شود
        if (overflowLock) {
            //در صورت گذر از تعداد مجاز خطا برگشت داده میشود
            //اطلاعات قابل نمایش برای کلاینت
            var activeDevice = []
            //فیلتر اطلاعات برای نمایش کلاینت
            for (const rToken of refTokens) {
                var sessionInfo = await client.get(rToken)
                sessionInfo = JSON.parse(sessionInfo)
                log.red(sessionInfo)
                activeDevice.push({ userAgent: sessionInfo.userAgent, userIp: sessionInfo.ipv4, loginTime: sessionInfo?.loginTime });
            }

            return err({
                status: false,
                statusCode: 401,
                msg: 'The number of concurrently active users has been filled',
                activeDevice: activeDevice
            })
        } else {

            var min = 1000000000000000;
            var tempToken
            //در این حلقه اخرین ورود بر اساس زمان بدست اورده میشود
            //همچنین باید سشن دارای کمترین اولیت باشد
            for (const rToken of refTokens) {
                var sessionInfo = await client.get(rToken)
                sessionInfo = JSON.parse(sessionInfo)
                if (min > sessionInfo?.loginTime && (sessionInfo?.priority == '0' || !sessionInfo?.priority)) {
                    min = sessionInfo?.loginTime
                    tempToken = rToken
                }
            }

            if (!tempToken) {
                min = 1000000000000000;
                for (const rToken of refTokens) {
                    var sessionInfo = await client.get(rToken)
                    sessionInfo = JSON.parse(sessionInfo)
                    if (min > sessionInfo?.loginTime) {
                        min = sessionInfo?.loginTime
                        tempToken = rToken
                    }
                }
            }
            if (tempToken)
                await client.del(tempToken)
        }
    }

    var loginTime = new Date().getTime()
    var info = {
        userId,
        ipv4,
        moreInfo,
        userAgent,
        loginTime,
        priority
    }


    info = JSON.stringify(info)
    //کلید دسترسی محدود به ای پی میشود

    var token = encrypt.getRandomKey(25)
    await client.set(
        process.env.PORT + 'refreshToken:' + userId + ":" + token,
        info,
        { EX: RT_TTL_S }
    );

    res(token)
    return token
}

async function removeSession(refToken, err = () => { }, res = () => { }) {
    try {
        setTimeout(async () => {
            var refTokens = await client.keys("*" + refToken + "*")
            var a = await client.del(refTokens)
            res(a)
            return a;
        }, 2000)
    } catch (e) {
        return err({ status: false, msg: 'invaled token' })
    }
}

async function isTrueSession(req, res, next) {
    try {
        var rt = req?.query?.refresh
        if (!rt) {
            //session is not send
            return next(); //output.accessError(res,req)
        }
        var sessionKey = await client.keys("*" + rt + "*")
        if (sessionKey.length == 0) {
            // session not find
            return output.accessError(req, res, rt)
        }

        var session = await client.get(sessionKey[0]);
        session = JSON?.parse(session);
        if (session.userAgent.ua != req.ua.ua) {
            // fake session
            return output.accessError(req, res, rt)
        }
        req.userInfo = session;
        removeSession(rt)
        next()

    } catch (e) {

    }

}

module.exports = {
    addSession: addSession,
    generateAccessToken: generateAccessToken,
    isTrueAccessToken: isTrueAccessToken,
    accessTokenInfo: accessTokenInfo,
    isTrueSession: isTrueSession,
    removeSession: removeSession
}