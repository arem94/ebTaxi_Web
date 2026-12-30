const authentication = require("../helper/authentication");
const { setSocket, setDriverSocket, setCustomerSocket, setPanelSocket } = require("./instance");
const redisDB = require('./../config/redis');
let client = null
const socket = require("socket.io");

const uaParser = require('ua-parser-js');
var coreDB = require('../controller/db/core');

module.exports.start = async function (server) {
    client = await redisDB.ensureConnected();

    setDriverSocket(startSocket('driver', process.env.DRIVER_AT_TTL_S, server));
    setCustomerSocket(startSocket('customer', process.env.CUSTOMER_AT_TTL_S, server));
    setPanelSocket(startSocket('panel', process.env.PANEL_AT_TTL_S || process.env.CUSTOMER_AT_TTL_S, server));
}

function startSocket(chanel, ttl, server) {
    const io = socket(server, {
        path: '/' + chanel + 'Socket',
        pingTimeout: 60000,
        pingInterval: 25000,
        cors: {
            origin: "*"
        },
        transports: ["polling", "websocket", "webtransport"]
    });

    io.on('connection', async (socket) => {
        var req = socket.request;
        var at = socket?.handshake?.auth['x-auth-token'];
        if (!at)
            at = socket?.handshake?.headers['x-auth-token'];
        var ua = uaParser(req.headers['user-agent']);
        // var at = req.headers['x-auth-token'];
        var ipv4 = req.headers['x-forwarded-for'] || req.socket.remoteAddress;
        var info = await authentication.accessTokenInfo(ttl, at, ipv4, ua)

        if (!info) {
            var res = {
                statusCode: 401
                , content: 'دسترسی شما باطل شده است مجدد تلاش فرمایید'
                , title: 'عدم دسترسی'
            }
            io.to(socket.id).emit('error', res);
            socket.disconnect()
            return
        } else {
            socket.on('disconnect', (e) => {
                // var socketId = client.get(chanel + ':'+info.userId)
                // if()
                // client.del(chanel + ':' + info.userId)
                if (process.env.SocketLog == 1)
                    console.log(chanel, 'disconnected', e, info.userId, socket.id);
                coreDB.addConnectionLog(info.userId, socket.id, 0, chanel)

            })
            await client.set(chanel + ':' + info.userId, socket.id)
            if (process.env.SocketLog == 1)
                console.log(chanel, 'try connecting to server with token : ', socket.id, info.userId);
            coreDB.addConnectionLog(info.userId, socket.id, 1, chanel)
        }

        socket.on("receipt", (messageId) => {
            //TODO set deliver message here
            coreDB.setMsgDeliver(messageId)
        })
    });

    return io;
}

