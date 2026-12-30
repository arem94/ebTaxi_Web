var items = {
    tripCount: 'تعداد',
    smartCode: 'کد راننده',

    driverName: 'نام راننده',
    driverType: 'نوع راننده',
    driverCode: 'کد در خط',
    drv3Code: 'کد 3 رقمی',
    lineName: 'نام خط',
    plaque: 'شماره پلاک',
    sumMonth1: 'فروردین',
    sumMonth2: 'اردیبهشت',
    sumMonth3: 'خرداد',
    sumMonth4: 'تیر',
    sumMonth5: 'مرداد',
    sumMonth6: 'شهریور',
    sumMonth7: 'مهر',
    sumMonth8: 'آبان',
    sumMonth9: 'آذر',
    sumMonth10: 'دی',
    sumMonth11: 'بهمن',
    sumMonth12: 'اسفند',
    sumAllMonth: 'جمع کل',

    saveDateStr: "تاریخ ذخیره",
    cancelCount: "تعداد کنسلی ",
    successCount: "تعداد موفق ",
    fromNativeApp: "موفق اپ موبایل",
    fromNativeAppCancel: "اپ موبایل کنسلی",
    fromWebApp: "وب اپ موفق",
    fromWebAppCancel: "وب اپ کنسلی",
    fromCall: "تماس موفق",
    fromCallCancel: "تماس کنسل",
    allPrice: "کل مبلغ"


}

var en2fa = (key) => {
    if (items[key])
        return items[key]
    else
        return key
}
module.exports = {
    en2fa
} 