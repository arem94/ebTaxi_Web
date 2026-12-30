const redis = require('redis');
const log = require('./../helper/log');

// Create a redis client
// module.exports = { client: client }

var client = null;
let subscriber = null;

module.exports.connect2DB = function () {
    if (client == null) {
        client = redis.createClient(process.env.REDIS_SERVER + ':' + process.env.REDIS_PORT);
        client.on('connect', () => log.green('Connected to Redis!'));
        client.on('error', (err) => log.red('Redis Client Error', err));
        client.connect();
    }

    return client;
}


module.exports.getSubscriber = async function () {

    if (subscriber == null) {

        const client = await module.exports.connect2DB();

        subscriber = client.duplicate();

        subscriber.on('error', (err) => {
            log.red('Redis Subscriber Error', err);
        });

        await subscriber.connect();

        log.green('Redis Subscriber Connected!');
    }

    return subscriber;
};