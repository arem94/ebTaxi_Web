const { getPanelSocket } = require("./instance");
const client = require("../config/redis").connect2DB()

module.exports = async (userId, msg, msgId) => {
    var io = getPanelSocket()
    var socketId = await client.get('panel:' + userId)
    io?.to(socketId).emit('message', msg, msgId);
}

