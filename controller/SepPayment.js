var soap = require('soap');
var sql = require('mssql');

function requestToken(amount, redirectUrl, resNum, merchantID, callBack, error) {
    var url = "https://sep.shaparak.ir/Payments/InitPayment.asmx?WSDL";
    var params = {
        TermID: merchantID,
        ResNum: resNum,
        TotalAmount: amount,
        SegAmount1: 0,
        SegAmount2: 0,
        SegAmount3: 0,
        SegAmount4: 0,
        SegAmount5: 0,
        SegAmount6: 0,
        AdditionalData1: 0,
        AdditionalData2: 0,
        Wage: 0,
        RedirectUrl: redirectUrl
    }
    soap.createClient(url, function (err, client) {
        if (err) {

            error(err);
            return
        }
        client.RequestToken(params, function (err, res) {
            try {
                if (err) {
                    error(err)
                    return;
                }
                var token = res.result.$value
                var er = TransactionChecking(token);
                if (er) {
                    return error(er)
                }
                callBack(token)
            } catch (e) {
                error(e);
            }
        });

    });

}
function checkRefNum(refNum, merchantId, amount, callBack, error) {
    var url = "https://sep.shaparak.ir/payments/referencepayment.asmx?WSDL";
    var params = { String_1: refNum, String_2: merchantId };
    soap.createClient(url, function (err, client) {
        if (err) {
            error(err, 0);
            return
        }
        client.verifyTransaction(params, function (err, res) {
            try {
                if (err) {
                    error(err, 0)
                    return;
                }
                var value = res.result.$value
                if (value = amount) {
                    callBack()
                } else {
                    error(notifyStatus(value), value);
                }
            } catch (e) {
                error(e, 0);
            }
        });

    });
}

function TransactionChecking(erroCode) {
    var isError = false;
    var errorMsg = null;

    switch (Number(erroCode)) {
        case -1:		//TP_ERROR
            isError = true;
            errorMsg = "خطای در پردازش اطلاعات ارسالی";
            break;
        case -2:		//ACCOUNTS_DONT_MATCH
            isError = true;
            errorMsg = "بروز خطا در هنگام تاييد رسيد ديجيتالي در نتيجه خريد شما تاييد نگرييد" + "-2";
            break;
        case -3:		//BAD_INPUT
            isError = true;
            errorMsg = "ورودیها حاوی کارکترهای غیرمجاز میباشند";
            break;
        case -4:		//INVALID_PASSWORD_OR_ACCOUNT
            isError = true;
            errorMsg = "خطاي دروني سيستم درهنگام بررسي صحت رسيد ديجيتالي در نتيجه خريد شما تاييد نگرييد" + "-4";
            break;
        case -6:		//DATABASE_EXCEPTION
            isError = true;
            errorMsg = " سند قبلا برگشت کامل یافته است. یا خارج از زمان 30 دقیقه ارسال شده است";
            break;
        case -7:		//ERROR_STR_NULL
            isError = true;
            errorMsg = "رسید دیجیتالی تهی است.";
            break;
        case -8:		//ERROR_STR_TOO_LONG
            isError = true;
            errorMsg = " طول ورودیها بیشتر از حد مجاز است";
            break;
        case -9:		//ERROR_STR_NOT_AL_NUM
            isError = true;
            errorMsg = " وجود کارکترهای غیرمجاز در مبلغ برگشتی";
            break;
        case -10:	//ERROR_STR_NOT_BASE64
            isError = true;
            errorMsg = "رسید دیجیتالی به صورت 64Base نیست )حاوی کاراکترهای غیرمجاز است(";
            break;
        case -11:	//ERROR_STR_TOO_SHORT
            isError = true;
            errorMsg = " طول ورودیها کتتر از حد مجاز است";
            break;
        case -12:		//ERROR_STR_NULL
            isError = true;
            errorMsg = "مبلغ برگشتی منفی است";
            break;
        case -13:		//ERROR IN AMOUNT OF REVERS TRANSACTION AMOUNT
            isError = true;
            errorMsg = "خطا در پردازش رسيد ديجيتالي در نتيجه خريد شما تاييد نگريي مبلغ برگشتی برای برگشت جزئی بیش از مبلغ برگشت نخوردهی رسید دیجیتالی است";
            break;
        case -14:	//INVALID TRANSACTION
            isError = true;
            errorMsg = "چنین تراکنشی تعریف نشده است";
            break;
        case -15:	//RETERNED AMOUNT IS WRONG
            isError = true;
            errorMsg = "مبلغ برگشتی به صورت اعشاری داده شده است";
            break;
        case -16:	//INTERNAL ERROR
            isError = true;
            errorMsg = "خطای داخل سیستم";
            break;
        case -17:	// REVERS TRANSACTIN FROM OTHER BANK
            isError = true;
            errorMsg = "برگشت زدن جزیی تراکنش مجاز نمی باشد";
            break;
        case -18:	//INVALID IP
            isError = true;
            errorMsg = "IP Address فروشنده نامعتبر است یا رمز تارع بازگشتی اشتباه است";
            break;
    }
    return errorMsg;
}

function notifyStatus(erroCode) {
    var errorMsg = null;

    switch (Number(erroCode)) {
        case -1:		//TP_ERROR
            errorMsg = " تراکنش توسط خریدار کنسل شده است";
            break;
        case 79:
            errorMsg = " مبلغ سند برگشتی، از مبلغ تراکنش اصلی بیشتر است";
            break;
        case 12:
            errorMsg = "درخواست برگشت یک تراکنش رسیده است، در حالی که تراکنش اصلی پیدا نتی شود"
            break;
        case 14:
            errorMsg = "شماره کارت نامعتبر است."
            break;
        case 15:
            errorMsg = "چنین صادر کننده کارتی وجود ندارد."
            break;
        case 33:
            errorMsg = "از تاریخ انقضای کارت گذشته است و کارت دیگر معتبر نیست."
            break;
        case 38:
            errorMsg = "رمز کارت 3 مرتبه اشتباه وارد شده است در نتیجه کارت غیر فعال خواهد شد"
            break;
        case 55:
            errorMsg = "خریدار رمز کارت را اشتباه وارد کرده است"
            break;
        case 61:
            errorMsg = "مبلغ بیش از سقف برداشت می باشد."
            break;
        case 93:
            errorMsg = " امکان سند خوردن وجود ندارد."
            break;
        case 68:
            errorMsg = " تراکنش در شبکه بانکی انقضا خورده است"
            break;
        case 34:
            errorMsg = "خریدار یا فیلد 2CVV و یا فیلد ExpDate را اشتباه وارد"
            break;
        case 51:
            errorMsg = " موجودی حساب خریدار، کافی نیست."
            break;
        case 84:
            errorMsg = "سیستم بانک صادر کننده کارت خریدار، در وضعیت عتلیاتی نیست"
            break;
        case 96:
            errorMsg = " کلیه خطاهای دیگر بانکی باعث ایجاد چنین خطایی می گردد"
            break;
        case 58:
            errorMsg = "خطای پذیرنده"
            break;

        default:
            errorMsg = "خطای نامشخص"
            break;
    }
    return errorMsg;
}

module.exports = {
    requestToken: requestToken,
    checkRefNum: checkRefNum,
    notifyStatus: notifyStatus
}

