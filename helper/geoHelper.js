const proxy = require('../config/proxy');
const axios = require('axios');
const log = require('./log');
const { fa2En } = require('./numberHelper');

async function calcDistance(...addresses) {
    var distanceMatrix = [];
    var durationMatrix = [];
    try {
        if (addresses.length == 1) {
            return [distanceMatrix, durationMatrix]
        }
        //making the url

        var origin = "";
        for (var i = 0; i < addresses.length - 1; i++) {
            origin += addresses[i].lat + "," + addresses[i].lng + "|";
        }
        origin = origin.substring(0, origin.length - 1);

        var destination = "";
        for (var i = 1; i < addresses.length; i++) {
            destination += addresses[i].lat + "," + addresses[i].lng + "|";
        }
        destination = destination.substring(0, destination.length - 1);


        var url = `https://api.neshan.org/v1/distance-matrix?origins=${origin}&destinations=${destination}`;
        //urlencode the url
        url = encodeURI(url);
        var params = {
            headers: {
                'Api-Key': process.env.NESHAN_KEY
            },
            proxy: proxy.proxy()
        };


        log.cyan(url, params)
        var response = await axios.get(url, params);

        for (var i = 0; i < Object.keys(response.data.rows).length; i++) {
            distanceMatrix[i] = [];
            durationMatrix[i] = [];
            distanceMatrix[i] = response.data.rows[i].elements[i].distance.value;
            durationMatrix[i] = response.data.rows[i].elements[i].duration.value;
        }
        return [distanceMatrix, durationMatrix]
    } catch (e) {
        return [distanceMatrix, durationMatrix]

    }

}

module.exports = {
    calcDistance,
}