class User {

    userCode = null
    userName = null
    vehicleCode = null
    personalCode = null
    smartCode = null

    constructor(userCode, userName, vehicleCode, personalCode,smartCode) {
        this.userCode = userCode;
        this.userName = userName;
        this.vehicleCode = vehicleCode;
        this.personalCode = personalCode;
        this.smartCode = smartCode;
    }


    setUserCode(userCode) {
        this.userCode = userCode;
        return this;
    }
    getUserCode() {
        return this.userCode;
    }
    setUserName(userName) {
        this.userName = userName;
        return this;
    }
    getUserName() {
        return this.userName;
    }
    setVehicleCode(vehicleCode) {
        this.vehicleCode = vehicleCode;
        return this;
    }
    getVehicleCode() {
        return this.vehicleCode;
    }
    setPersonalCode(personalCode) {
        this.personalCode = personalCode;
        return this;
    }
    getPersonalCode() {
        return this.personalCode;
    }

    setSmartCode(smartCode) {
        this.smartCode = smartCode;
        return this;
    }
    getPersonalCode() {
        return this.smartCode;
    }
    
}

module.exports = {User:User}