const redis = require("redis");
const log = require("../helper/log");

let client = null;
let clientConnectPromise = null;
let subscriber = null;
let subscriberConnectPromise = null;

function getRedisUrl() {
    const server = process.env.REDIS_SERVER || process.env.REDIS_CLIENT;
    const port = process.env.REDIS_PORT || 6379;

    if (!server) {
        throw new Error("REDIS_SERVER (or REDIS_CLIENT) is not configured");
    }

    if (/^rediss?:\/\//i.test(server)) {
        return server;
    }

    if (/:[0-9]+$/.test(server)) {
        return `redis://${server}`;
    }

    return `redis://${server}:${port}`;
}

// Keep this synchronous for existing callers that retain the client instance.
function connect2DB() {
    if (!client) {
        client = redis.createClient({
            url: getRedisUrl()
        });

        client.on("connect", () => log.green("Connected to Redis!"));
        client.on("error", err => log.red("Redis Client Error:", err));

        clientConnectPromise = client.connect().catch(err => {
            log.red("Redis connection failed:", err);
            client = null;
            clientConnectPromise = null;
            throw err;
        });
    }

    return client;
}

async function ensureConnected() {
    const current = connect2DB();

    if (current.isReady) {
        return current;
    }

    await clientConnectPromise;
    return current;
}

async function getSubscriber() {
    if (subscriber?.isReady) {
        return subscriber;
    }

    if (subscriberConnectPromise) {
        return subscriberConnectPromise;
    }

    subscriberConnectPromise = (async () => {
        const baseClient = await ensureConnected();
        const nextSubscriber = baseClient.duplicate();

        nextSubscriber.on("error", err => {
            log.red("Redis Subscriber Error:", err);
        });

        await nextSubscriber.connect();
        subscriber = nextSubscriber;

        log.green("Redis Subscriber Connected!");
        return subscriber;
    })();

    try {
        return await subscriberConnectPromise;
    } finally {
        subscriberConnectPromise = null;
    }
}

module.exports = {
    connect2DB,
    ensureConnected,
    getSubscriber
};
