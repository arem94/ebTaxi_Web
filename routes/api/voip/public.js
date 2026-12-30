const express = require('express');
const router = express.Router();
const { body, query, validationResult } = require('express-validator');
const output = require('../../../helper/output-V2');
const axios = require('axios');
const db = require('../../../controller/db/credit');
const { requestToken, notifyStatus, checkRefNum } = require('../../../controller/SepPayment');

router.get('/voice/:voiceId', async (req, res) => {
    const voiceId = req.params.voiceId;
    try {
        const response = await axios({
            url: `${process.env.VOIP_ADDRESS}/api/voip/getvoice/${voiceId}`,
            method: 'GET',
            responseType: 'stream'
        });
        response.data.pipe(res);
    } catch (error) {
        res.status(500).send('Error downloading the file');
    }
})

// router.delete('/trip', async (req, res) => {
//     const voiceId = req.params.voiceId;
//     try {
//         const response = await axios({
//             url: `${process.env.VOIP_ADDRESS}/api/voip/getvoice/${voiceId}`,
//             method: 'GET',
//             responseType: 'stream'
//         });
//         console.log(response)
//         response.data.pipe(res);
//     } catch (error) {
//         res.status(500).send('Error downloading the file');
//     }
// })


module.exports = router