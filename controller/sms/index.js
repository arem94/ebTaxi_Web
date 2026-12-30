var kavehnegar = require("./kavehnegar")
var negin3300 = require("./negin3300")
var log = require("./../../helper/log");
var magfa = require("./magfa");
const apim = require("./apim");

var activePanel = process.env.ACTIVE_PANEL;
function sendSmsVerify(verifyCode, receptor, hashCode) {
    log.cyan(receptor, 'verifyCode : ', verifyCode)

    if (activePanel == 'NEGIN') {
        log.red('SEND BY NEGIN')
        negin3300.sendSmsVerify(verifyCode, receptor, hashCode)
    } else if (activePanel == 'MAGFA') {
        log.red('SEND BY MAGFA')
        magfa.sendSmsVerify(verifyCode, receptor, hashCode)
    } else if (activePanel == 'APIM') {
        log.red('SEND BY APIM')
        apim.sendSmsVerify(verifyCode, receptor, hashCode)
    } else if (activePanel == 'KAVEH-S') {
        log.red('SEND BY KAVEHNEGAR KHADAMATI')
        kavehnegar.sendSmsVerify_S(verifyCode, receptor, hashCode)
    } else {
        log.red('SEND BY KAVEHNEGAR')
        kavehnegar.sendSmsVerify(verifyCode, receptor, hashCode)
    }
}

function sendMessage(message, receptor) {
    log.cyan(receptor, message)
    if (activePanel == 'NEGIN') {
        negin3300.sendMessage(message, receptor)
    } else if (activePanel == 'MAGFA') {
        magfa.sendMessage(message, receptor)
    } else if (activePanel == 'APIM') {
        apim.sendMessage(message, receptor)
    } else {
        kavehnegar.sendMessage(message, receptor)
    }
}

function sendTemplate(template, token1, token2, token3, receptor, token20, token10) {
    log.cyan(receptor, template)
    kavehnegar.sendTemplate(template, token1, token2, token3, token10, token20, receptor)
}

module.exports = {
    sendSmsVerify: sendSmsVerify,
    sendMessage: sendMessage,
    sendTemplate: sendTemplate
}


