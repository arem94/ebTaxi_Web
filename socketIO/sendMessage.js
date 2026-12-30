const { getSocket, getCustomerSocket } = require("./instance");
const client = require("../config/redis").connect2DB()

module.exports = async (userId, msg,chanel) => {
    // var io = getSocket()

    // var keys = await client.keys('customer:' + userId + ':*')
    // keys.forEach(async key => {
    //     var socketId = await client.get(key)
    //     io.to(socketId).emit('message', msg);
    // });

    var io = getCustomerSocket()
    var socketId = await client.get(chanel+':' + userId)
    var id = 1
    io.to(socketId).emit('message', msg,id);
}
