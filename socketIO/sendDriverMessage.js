const { getSocket, getDriverSocket } = require("./instance");
const client = require("../config/redis").connect2DB()

module.exports = async (userId, msg, msgId) => {
    var io = getDriverSocket()
    var socketId = await client.get('driver:' + userId)
    io?.to(socketId).emit('message', msg, msgId);
}

