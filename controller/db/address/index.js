var sql = require('mssql');
const connections = require('../../../config/sqlConnections')
const fs = require('fs');
const path = require('path');
const redisDB = require('./../../../config/redis').connect2DB();
const opDB = require('./../operator/index');
const { normalizeAddress, extractUntilFirstNumber } = require('./../../../helper/normalizer');
const outputV2 = require('./../../../helper/output-V2');
const { default: axios } = require('axios');

const cache = {};

function loadQuery(fileName) {
    if (!cache[fileName]) {
        cache[fileName] = fs.readFileSync(
            path.join(__dirname, './queries', fileName),
            'utf8'
        );
    }
    return cache[fileName];
}

async function getSearchAddressType() {
    try {
        var res = await connections().query("select isnull(opSearchAddressType,0) as opSearchAddressType from savabet")
        var result = res?.recordset[0]?.opSearchAddressType
        return result
    } catch {
        return 0
    }
}

async function searchAddress(req, res) {
    var searchAddress = req?.body?.searchAddress

    if (req?.body?.normalizerEnable == 1) {
        searchAddress = normalizeAddress(searchAddress)
        searchAddress = extractUntilFirstNumber(searchAddress);
    }

    if (req?.body?.type < 2) {
        var searchAddressType = await getSearchAddressType()
        if (searchAddressType == 0) {
            axios.get(process.env.MICROSERVICE_PATH + ":1001/geo/search-address", {
                params: {
                    lat: req.body?.lat,
                    lng: req.body?.lng,
                    searchCity: req.body?.cityName,
                    searchTerm: searchAddress,
                    type: 'NESHAN'
                }
            }).then(result => {
                outputV2.response(req, res, result?.data?.items)
            }).catch(err => {
                outputV2.error(req, res, "err", err)
            })
        } else {
            opDB.getStationList(req.body, (result) => {
                outputV2.response(req, res, result)
            }, (err) => {
                outputV2.error(req, res, "err", err)
            })
        }
    } else if (req?.body?.type == 2) {
        opDB.getCurrentAddressV2(req.body, result => {
            outputV2.response(req, res, result)
        }, err => {
            outputV2.error(req, res, err, err)
        })
    }


}
module.exports = {
    searchAddress
}