const redisDB = require('@/config/redis');

async function publishEventRedis(eventName, data) {

    const client = redisDB.connect2DB();

    const event = {
        eventId: require('crypto').randomUUID(),
        eventName,
        data,
        createdAt: Date.now()
    };

    await client.publish(
        `EVENTS:${eventName}`,
        JSON.stringify(event)
    );

    return event.eventId;
}

module.exports = { publishEventRedis };