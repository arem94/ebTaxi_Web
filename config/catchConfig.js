const client = require('./../config/redis').connect2DB();

async function cacheMiddleware(req, res, next) {
    // فقط برای GET کار کنه
    if (req.method !== 'GET') {
        return next();
    }

    const cacheTTL = 30; // ثانیه
    const key = "cache:" + req.originalUrl;

    try {
        const cached = await client.get(key);
        if (cached) {
            console.log('✅ پاسخ از کش Redis بازگردانده شد:', key);
            try {
                // سعی کن JSON parse کنی (برای object)
                return res.send(JSON.parse(cached));
            } catch {
                // اگر string ساده بود
                return res.send(cached);
            }
        }
    } catch (err) {
        console.error('❌ Redis GET error:', err);
    }

    // override کردن res.send تا قبل از ارسال پاسخ، در Redis ذخیره کنه
    const originalSend = res.send.bind(res);
    res.send = (body) => {
        try {
            let dataToStore = body;

            // اگر body از نوع object بود، string کن
            if (typeof body === 'object' && !Buffer.isBuffer(body)) {
                dataToStore = JSON.stringify(body);
            }

            // ذخیره در Redis با TTL
            client.set(key, dataToStore, { EX: cacheTTL })
                .catch(err => console.error('❌ Redis SET error:', err));

        } catch (err) {
            console.error('❌ Cache store error:', err);
        }

        // ارسال پاسخ اصلی
        originalSend(body);
    };

    next();
}

module.exports = { cacheMiddleware };
