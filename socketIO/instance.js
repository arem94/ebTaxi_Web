var driverIO = null;
var customerIO = null;
var panelIO = null;

module.exports.setDriverSocket = function (_io) {
    driverIO = _io;
}

module.exports.getDriverSocket = function () {
    return driverIO;
}
module.exports.setCustomerSocket = function (_io) {
    customerIO = _io;
}

module.exports.getCustomerSocket = function () {
    return customerIO;
}
module.exports.setPanelSocket = function (_io) {
    panelIO = _io;
}

module.exports.getPanelSocket = function () {
    return panelIO;
}