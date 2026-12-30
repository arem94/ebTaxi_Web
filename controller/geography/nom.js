const axios = require('axios');
const proxy = require('../../config/proxy');
const log = require('../../helper/log');
const { fa2En, number2PersianText } = require('../../helper/numberHelper');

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
            console.log("error = " + err);
            response([-1], [-1])
            log.red(err)

        });
}

function location2Address(lat, lng, response, error) {
    // http://arak.efspco.ir:8090
    // https://nominatim.openstreetmap.org
    var path = process.env.LOC2ADD_PATH ? process.env.LOC2ADD_PATH : 'https://nominatim.openstreetmap.org'
    var url = `${path}/reverse.php?lat=${lat}&lon=${lng}&zoom=17&format=jsonv2`;
    //urlencode the url
    url = encodeURI(url);
    var params = {
        timeout: 6000,
        headers: {
            'Accept-Language': 'fa-IR',
        },
        proxy: proxy.proxy()
    };

    axios.get(url, params)
        .then(data => {

            var address = (data.data?.address?.city ? data.data?.address?.city + '، ' : '') +
                (data.data?.address?.neighbourhood ? data.data?.address?.neighbourhood + '، ' : '') +
                (data.data?.name ? data.data?.name : '')

            response(fa2En(address),
                data.data.lat,
                data.data.lon
            )
        }).catch(err => {
            console.log(err)
            error("خطای در دریافت ادرس از سرور های نقشه رخ داده است")
        });
}

function searchAddress(lat, lng, searchTerm, searchCity, response, error) {

    var path = process.env.LOC2ADD_PATH ? process.env.LOC2ADD_PATH : 'https://nominatim.openstreetmap.org'
    var url = `${path}/search.php?q=${searchTerm}&viewbox=${lng - 0.5},${lat - 0.5},${lng - (-0.5)},${lat - (-0.5)}&polygon_geojson=1&format=jsonv2`
    //urlencode the url

    url = encodeURI(url);
    var params = {
        timeout: 6000,
        headers: {
            'Accept-Language': 'fa-IR',
        },
        proxy: proxy.proxy()
    };

    axios.get(url, params)
        .then(res => {
            var result = res.data.map((item) => {
                return {
                    address: fa2En(item.name),
                    title: fa2En(item.name),
                    category: item?.display_name,
                    type: '',
                    region: item?.display_name,
                    neighbourhood: item?.display_name,
                    location: { x: parseFloat(item.lon), y: parseFloat(item.lat), z: null },
                    lat: item.lat, lng: item.lon
                }
            })
            response({ count: result.length, items: result })
        }).catch(err => {
            console.log(err)
            error("خطای در دریافت ادرس از سرور های نقشه رخ داده است")
        });
}

function direction(oLat, oLng, d1Lat, d1Lng, response, error) {

    var url = `https://routing.openstreetmap.de/routed-car/route/v1/driving/${oLng},${oLat};${d1Lng},${d1Lat}`;
    //urlencode the url
    var url = encodeURI(url);
    var params = {
        timeout: 4000,
        params: {

            steps: 'true'
        },
        proxy: proxy.proxy()
    };

    axios.get(url, params)
        .then(res => {
            var routes = res?.data?.routes
            if (routes.length > 0) {
                var routePath = routes[0]?.geometry
                var summary = routes[0]?.legs[0]?.summary
                var distance = routes[0]?.distance
                var distanceStr = Math.round(distance / 1000) + ' کیلومتر'

                var duration = routes[0]?.duration
                var durationStr = Math.round(duration / 60) + ' دقیقه'
                var traffic = 0
                var trafficStr = 'بدون ترافیک'

                var steps = routes[0]?.legs[0]?.steps

                var returnValue = {
                    routePath,
                    summary,
                    distance,
                    distanceStr,
                    duration,
                    durationStr,
                    traffic,
                    trafficStr,
                    steps,
                    status: true
                }
                response(returnValue)
            } else {
                var returnValue = {
                    status: false,
                    msg: 'مسیری یافت نشد'
                }
                error(returnValue)
            }

        }).catch(err => {
            var returnValue = {
                status: false,
                msg: 'خطای در مسیریابی',
                fullMsg: err
            }
            error(returnValue)
        });
}


function geocoding(searchCity,searchTerm,  response, error) {

    var url = `https://nom.com/geocoding?address=${searchCity + " " + searchTerm}`;
    //urlencode the url
    url = encodeURI(url);
    var params = {
        timeout: 15000,

        headers: {
            'Api-Key': process.env.NESHAN_KEY
        },
        proxy: proxy.proxy()

    };

    axios.get(url, params)
        .then(res => {

            var status = res?.data?.status
            if (status.toLowerCase() == "OK".toLowerCase()) {
                var lat = res?.data?.location?.y
                var lng = res?.data?.location?.x
                response[lat, lng]
            } else {
                error("موقعیت آدرس مورد نظر یافت نشد")
            }

        }).catch(err => {
            console.log(err)
            error("خطای در دریافت ادرس از سرور های نشان رخ داده است")
        });
}

module.exports = {
    calcDistance: calcDistance,
    location2Address: location2Address,
    searchAddress: searchAddress,
    direction: direction,
    geocoding: geocoding
}


