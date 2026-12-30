async function log(bgColor, txtColor, messages) {
    var message = ''
    await messages.forEach(element => {
        if (typeof (element) == 'object')
            message += JSON.stringify(element) + '   ';
        else
            message += element + '   ';
    });

    console.log(txtColor, message, FgWhite)
}

function logD(txtColor, messages) {
    log(BgBlack, txtColor, messages)
}
function custome(bgColor, txtColor, ...message) {
    logD(bgColor, txtColor, message)
}
function yellow(...message) {
    logD(FgYellow, message)
}
function red(...message) {
    logD(FgRed, message)
}
function green(...message) {
    logD(FgGreen, message)
}
function white(...message) {
    logD(FgWhite, message)
}
function blue(...message) {
    logD(FgBlue, message)
}
function cyan(...message) {
    logD(FgCyan, message)
}
function magenta(...message) {
    logD(FgMagenta, message)
}


const FgBlack = "\x1b[30m"
const FgRed = "\x1b[31m"
const FgGreen = "\x1b[32m"
const FgYellow = "\x1b[33m"
const FgBlue = "\x1b[34m"
const FgMagenta = "\x1b[35m"
const FgCyan = "\x1b[36m"
const FgWhite = "\x1b[37m"

const BgBlack = "\x1b[40m"
const BgRed = "\x1b[41m"
const BgGreen = "\x1b[42m"
const BgYellow = "\x1b[43m"
const BgBlue = "\x1b[44m"
const BgMagenta = "\x1b[45m"
const BgCyan = "\x1b[46m"
const BgWhite = "\x1b[47m"

module.exports = {
    yellow: yellow,
    red: red,
    green: green,
    white: white,
    cyan: cyan,
    blue: blue,
    magenta: magenta,
    custome: custome,
    FgBlack: FgBlack,
    FgRed: FgRed,
    FgGreen: FgGreen,
    FgYellow: FgYellow,
    FgBlue: FgBlue,
    FgMagenta: FgMagenta,
    FgCyan: FgCyan,
    FgWhite: FgWhite,

    BgBlack: BgBlack,
    BgRed: BgRed,
    BgGreen: BgGreen,
    BgYellow: BgYellow,
    BgBlue: BgBlue,
    BgMagenta: BgMagenta,
    BgCyan: BgCyan,
    BgWhite: BgWhite,
}