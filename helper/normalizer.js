function extractUntilFirstNumber(text) {
    // این regex از ابتدا شروع میکنه و تا اولین عدد صحیح یا اعشاری میگیره، حتی اگر بهش متصل به حروف باشه
    const match = text?.match(/(.*?\d+(?:[.,]\d+)?)(?=[^\d.]|$)/);
    if (match) {

        if (match[1]?.length < 2) {
            return text
        }
        return match[1];
    }
    return text;
}

// =========== normalized address ============
function normalizeAddress(text) {
    text = text?.toLowerCase()?.trim();

    text = text?.replace(/([^\d\s])(\d+)/g, '$1 $2');
    text = text?.replace(/(\d+)([^\d\s])/g, '$1 $2');
    text = text?.replace(/ \. /g, '.');
    text = text?.replace(/\//g, '.');

    text = text?.replace(/\.\d+/g, '');

    // اعداد فارسی → انگلیسی
    const persianDigits = '۰۱۲۳۴۵۶۷۸۹';
    const englishDigits = '0123456789';
    for (let i = 0; i < persianDigits.length; i++) {
        const regex = new RegExp(persianDigits[i], 'g');
        text = text?.replace(regex, englishDigits[i]);
    }

    // اعداد عربی → انگلیسی
    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    for (let i = 0; i < arabicDigits.length; i++) {
        const regex = new RegExp(arabicDigits[i], 'g');
        text = text?.replace(regex, englishDigits[i]);
    }

    const replacements = {
        'ي': 'ی',
        'ك': 'ک',
        'آ': 'ا',
        'راست': '',
        'چپ': '',
        'سمت': '',
        'انتهای': '',
        'ابتدای': '',
        'انتها': '',
        'ابتدا': '',
        'بالا': '',
        'پایین': '',
        // 'نبش': '',
        // 'خیابان': '',
        // 'بلوار': '',
        ' بل ': ' بلوار ',
        'جنب': ' ',
        ' خ ': '',
        ' پ ': ' پلاک ',
        ' م ': ' میدان ',
        ' می ': '',
        ' میلان ': '',
        // ' به ': '',
        'ایستاده': '',
        // 'تقاطع': '',
        'نرسیده': '',
        'منتظر': '',
        'داخل': '',
        'حدفاصل ': '',
        ' ک ': '',
        'بانو باشد': '',
        // 'بعد از': '',
        'مترو': '',
        'ایستگاه': '',
        'اتوبوس': '',
        'کوچه': '',
        ' سا ': ' ساختمان ',
        ' چهار راه ': ' چهارراه ',
        ' چهاراه ': ' چهارراه ',
        '-': '',
        '_': ''
    };



    for (const [k, v] of Object?.entries(replacements)) {
        text = text?.split(k)?.join(v);
    }


    text = text?.replace(/پلاک\s*\d+/g, '');
    text = text?.replace(/\bپ\s*\d+\b/g, '');

    // بین X و Y → فقط X
    text = text?.replace(/بین\s+([^\s]*\d+[^\s]*)\s*و\s*(\d+)(?=\s|\.|،|$)/g, '$1');

    // "عدد و عدد" → فقط عدد اول
    text = text?.replace(/(\d+)\s*و\s*(\d+)/g, '$1');


    text = text?.replace(/بین/g, ' ');
    text = text?.replace(/\s+/g, ' ')?.trim();


    return text;
}

function normalizePersianChar(text) {

    // اعداد فارسی → انگلیسی
    const persianDigits = '۰۱۲۳۴۵۶۷۸۹';
    const englishDigits = '0123456789';
    for (let i = 0; i < persianDigits.length; i++) {
        const regex = new RegExp(persianDigits[i], 'g');
        text = text?.replace(regex, englishDigits[i]);
    }

    // اعداد عربی → انگلیسی
    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    for (let i = 0; i < arabicDigits.length; i++) {
        const regex = new RegExp(arabicDigits[i], 'g');
        text = text?.replace(regex, englishDigits[i]);
    }

    const replacements = {
        'ی': 'ي',
        'ك': 'ک',
        'آ': 'ا',
    };

    for (const [k, v] of Object?.entries(replacements)) {
        text = text?.split(k)?.join(v);
    }

    return text;
}

function splitAddress(fullAddress) {
    if (!fullAddress) {
        return [null, null];
    }

    fullAddress = fullAddress.trim();

    // مشابه regex پایتون: انتهای رشته رو چک میکنه
    const match = fullAddress.match(/(\d+\s*[A-Za-zآ-ی]*)$/);

    let streetName, streetNumber;
    if (match) {
        streetNumber = match[1].trim();
        streetName = fullAddress.substring(0, match.index).trim();
    } else {
        streetName = fullAddress;
        streetNumber = null;
    }

    return [streetName, streetNumber];
}


module.exports = { normalizeAddress, normalizePersianChar, splitAddress, extractUntilFirstNumber }