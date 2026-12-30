const axios = require('axios');
const proxy = require('../../config/proxy');
const log = require('../../helper/log');
const nom = require('./nom');
const msb = require('./msb');
const neshan = require('./neshan');
const { fa2En, number2PersianText } = require('../../helper/numberHelper');
const local = require('./local');

var distanceMatrix = [];
var durationMatrix = [];

function calcDistance(addresses, response) {

    if (addresses.length == 1) {
        return response([0], [0])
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
    axios.get(url, params)
        .then(data => {

            for (var i = 0; i < Object.keys(data.data.rows).length; i++) {
                distanceMatrix[i] = [];
                durationMatrix[i] = [];
                distanceMatrix[i] = data.data.rows[i].elements[i].distance.value;
                durationMatrix[i] = data.data.rows[i].elements[i].duration.value;

                // for (var j = 0; j < Object.keys(data.data.rows[i].elements).length; j++) {
                //     resultMatrix[i][j] = data.data.rows[i].elements[j].distance.value;
                // }
            }
            response(distanceMatrix, durationMatrix)
            log.red(distanceMatrix, durationMatrix)

        }).catch(err => {
            response([-1], [-1])
            log.red("neshan calcDistance")
        });
}

function location2Address(lat, lng, response, error) {
    if (process.env.LOC2ADD_TYPE == 'NESHAN') {
        neshan.location2Address(lat, lng, response, error)
    } else if (process.env.LOC2ADD_TYPE == 'MSB') {
        msb.location2Address(lat, lng, response, error)
    } else if (process.env.LOC2ADD_TYPE == 'LOCAL') {
        local.location2Address(lat, lng, response, error)
    } else {
        nom.location2Address(lat, lng, response, error)
    }
}


function searchAddress(lat, lng, searchTerm, searchCity, response, error) {
    if (process.env.LOC2ADD_TYPE == 'NESHAN') {
        neshan.searchAddress(lat, lng, searchTerm, searchCity, response, error)
    } else if (process.env.LOC2ADD_TYPE == 'MSB') {
        msb.searchAddress(lat, lng, searchTerm, searchCity, response, error)
    } else if (process.env.LOC2ADD_TYPE == 'LOCAL') {
        local.searchAddress(lat, lng, searchTerm, searchCity, response, error)
    } else {
        nom.searchAddress(lat, lng, searchTerm, searchCity, response, error)
    }
}

function direction(addresses, response, error) {
    if (process.env.LOC2ADD_TYPE == 'NESHAN') {
        neshan.direction(addresses, response, error)
    } else if (process.env.LOC2ADD_TYPE == 'MSB') {
        msb.direction(addresses, response, error)
    } else if (process.env.LOC2ADD_TYPE == 'LOCAL') {
        local.direction(addresses, response, error)
    } else {
        nom.direction(addresses, response, error)
    }
}

function geocoding(searchCity, address, response, error) {
    if (process.env.LOC2ADD_TYPE == 'NESHAN') {
        neshan.geocoding(searchCity, address, response, error)
    } else if (process.env.LOC2ADD_TYPE == 'MSB') {
        msb.geocoding(searchCity, address, response, error)
    } else if (process.env.LOC2ADD_TYPE == 'LOCAL') {
        local.geocoding(searchCity, address, response, error)
    } else {
        nom.geocoding(searchCity, address, response, error)
    }
}

module.exports = {
    calcDistance: calcDistance,
    location2Address: location2Address,
    searchAddress: searchAddress,
    direction: direction,
    geocoding: geocoding
}


