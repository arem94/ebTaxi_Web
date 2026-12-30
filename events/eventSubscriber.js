// const redisDB = require('@/config/redis');
// const log = require('@/helper/log');

// module.exports.subscribeEvent = async function (
//     eventName,
//     handler
// ) {
//     const subscriber = await redisDB.getSubscriber();

//     await subscriber.subscribe(
//         `events:${eventName}`,
//         async (message) => {
//             try {
//                 const event = JSON.parse(message);
//                 await handler(event.data, event);
//             } catch (err) {
//                 log.red(
//                     `Event processing error: ${eventName}`,
//                     err
//                 );
//             }
//         }
//     );

//     log.green(`Subscribed to events:${eventName}`);
// };