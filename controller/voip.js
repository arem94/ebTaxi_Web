const axios = require('axios');
const log = require('../helper/log');

function addToQueue(que, sipUser, opCode, response, error) {
    if (que.trim() == '') return
    if (sipUser.trim() == '') return

    var url = `${process.env.VOIP_ADDRESS}/api/voip/addToQueueFromMobileApp/${que}/${sipUser}/${opCode}`;
    url = encodeURI(url);
    var params = {
        headers: {
        },

    };
    axios.get(url, params)
        .then(res => {
            response(res.data)

        }).catch(err => {
            console.log("error addToQueue = " + err);
            // error(err)

        });
}
function removeFromQueue(que, sipUser, response, error) {

    if (!que) return
    if (que.trim() == '') return
    if (sipUser.trim() == '') return
    var url = `${process.env.VOIP_ADDRESS}/api/voip/removeFromQueue/${que}/${sipUser}`;
    url = encodeURI(url);
    var params = {
        headers: {
        },

    };
    axios.get(url, params)
        .then(res => {
            response(res?.data)

        }).catch(err => {
            console.log("error removeFromQueue = " + err);
            // error(err)

        });
}
function queueStatus(que, sipUser, response, error) {
    if (!que) return
    if (que.trim() == '') return
    if (sipUser.trim() == '') return
    var url = `${process.env.VOIP_ADDRESS}/api/voip/queueStatus/${que}/${sipUser}`;
    url = encodeURI(url);

    var params = {
        headers: {
        },

    };
    axios.get(url, params)
        .then(res => {
            response(res.data)

        }).catch(err => {
            console.log("error queueStatus = " + err);
            // error(err)

        });
}
function directCall(opUserCode, callerExtend, callee, response, error) {

    var url = `${process.env.VOIP_ADDRESS}/api/voip/directCall`;
    url = encodeURI(url);
    console.log("call IVR directCall = " + callerExtend);


    axios.post(url, {
        callerUserId: op,
        callerExtend,
        callee
    })
        .then(res => {
            response(res.data)
        }).catch(err => {
            console.log("error directCall = " + err);
            // error(err)
        });
}
function tripAssignDriverCall(drvMobile, tripCode, voipId, response, error) {

    var url = `${process.env.VOIP_ADDRESS}/api/voip/ivrCall`;
    url = encodeURI(url);

    console.log("call IVR AssignDriverCall = " + drvMobile);

    axios.post(url, {
        phoneNumber: drvMobile,
        tripCode: tripCode,
        voipId: voipId,
        callType: DRV_SRVC_NOTIFY

    })
        .then(res => {
            response(res.data)
        }).catch(err => {
            console.log("error tripAssignDriverCall = " + err);
            // error(err)
        });
}

const CUST_WAIT = 'CUST_WAIT';
const DRV_SRVC_CANCEL = 'DRV_SRVC_CANCEL';
const DRV_SRVC_NOTIFY = 'DRV_SRVC_NOTIFY';
const DRV_SRVC_VOICE_NOTIFY = 'DRV_SRVC_VOICE_NOTIFY';
const DRV_ARVD = 'DRV_ARVD';
const LOGON_REQ = 'OPR_LOGON_REQ';
const DRV_SEND = 'DRV_SEND';
const RES_START = 'RES_START';

const DRV_STATION_REMOVE = 'DRV_STATION_REMOVE';


function callIVR(drvMobile, callType, params) {
    var url = `${process.env.VOIP_ADDRESS}/api/voip/ivrCall`;
    url = encodeURI(url);
    console.log("call IVR : " +url)
    axios.post(url, {
        phoneNumber: drvMobile,
        callType: callType,
        ...params
    })
        .then(res => {
            log.green("call ivr success to" + drvMobile)
        }).catch(err => {
            log.red("call ivr error to", drvMobile, err?.message)
        });
}



async function getQueueMemberInfo() {
    try {

        var response = await axios.get(process.env.VOIP_ADDRESS + "/api/voip/QueueMembersInfo")
        var result = []
        response?.data?.map(queues => {
            var queueResult = []
            queues.map((item_, index) => {
                var memData = item_.split(',')
                var object = {
                    extentionName: memData[0],
                    isDynamic: memData[1] === '1',
                    isAvailable: memData[2] === '1',
                    callTaken: memData[3],
                    lastCallSec: memData[4],
                    queueNum: memData[5],
                    inCall: memData[6] === '1',
                    ringing: memData[7] === '1',
                    opCode: memData[8],
                    opName: memData[9],
                }
                queueResult.push(object)
            })
            result.push(queueResult)
        })
        return result
    } catch (e) {
        // console.log(e)
        log.red("QueueMembersInfo error voip.js line : 166")
        return []
    }
}

module.exports = {
    addToQueue: addToQueue,
    removeFromQueue: removeFromQueue,
    queueStatus: queueStatus,
    directCall,
    tripAssignDriverCall,
    callIVR,
    getQueueMemberInfo,
    CUST_WAIT,
    DRV_SRVC_CANCEL,
    DRV_SRVC_NOTIFY,
    DRV_SRVC_VOICE_NOTIFY,
    DRV_ARVD,
    LOGON_REQ,
    DRV_SEND
}


