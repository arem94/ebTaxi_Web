const { getSocket, getCustomerSocket } = require("./instance");
const client = require("../config/redis").connect2DB()

module.exports = async (userId, msg,msgId) => {

    var io = getCustomerSocket()
    var socketId = await client.get('customer:' + userId)
    
    io.to(socketId).emit('message', msg,msgId);
}
