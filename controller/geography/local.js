const axios = require('axios');
const proxy = require('../../config/proxy');
const log = require('../../helper/log');
const { fa2En, number2PersianText } = require('../../helper/numberHelper');



function calcDistance(addresses, response) {
    var distanceMatrix = [];
    var durationMatrix = [];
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
                const element = data.data.rows[i].elements[i];
                if (!element || element.status?.toLowerCase() !== "ok") {
                    distanceMatrix.push(-1);
                    durationMatrix.push(-1);
                } else {
                    distanceMatrix.push(element.distance.value);
                    durationMatrix.push(element.duration.value);
                }

            }
            response(distanceMatrix, durationMatrix)
            log.red(distanceMatrix, durationMatrix)
        }).catch(err => {
            log.red("NESHAN calcDistance error")

            response([-1], [-1])

        });
}


async function calcDistanceAsync(addresses) {
    // return [[0], [0]]
    var distanceMatrix1 = [];
    var durationMatrix1 = [];
    if (addresses?.length == 1) {
        return [[0], [0]]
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
    try {

        var data = await axios.get(url, params)
        for (var i = 0; i < Object.keys(data.data.rows).length; i++) {
            const element = data.data.rows[i].elements[i];
            if (!element || element.status?.toLowerCase() !== "ok") {
                distanceMatrix1.push(-1);
                durationMatrix1.push(-1);
            } else {
                distanceMatrix1.push(element.distance.value);
                durationMatrix1.push(element.duration.value);
            }

        }
        return [distanceMatrix1, durationMatrix1]
    } catch (e) {
        return [[-1], [-1]]
    }
}

function location2Address(lat, lng, response, error) {

    var url = `http://192.168.2.60:1001/geo/reverse?lat=${lat}&lng=${lng}`;
    //urlencode the url
    url = encodeURI(url);
    var params = {
        timeout: 15000
    };
    axios.get(url, params)
        .then(data => {
            if (data?.data?.street == null)
                response('')
            else
                response(data?.data?.city.trim()+" ،"+data?.data?.neighbourhood.trim()+" ،"+data?.data?.street.trim())
        }).catch(err => {
            log.red("local loc2address error")
            error(err)
        });
}



function searchAddress(lat, lng, searchTerm, searchCity, response, error) {

    var url = `https://api.neshan.org/v1/search?lat=${lat}&lng=${lng}&term=${searchTerm}`;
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

            var result = res?.data?.items?.map((item) => {
                if (item?.region?.includes(searchCity) || searchCity == null || searchCity == '' || searchCity == undefined)
                    return {
                        address: fa2En(item.address),
                        title: item?.title,
                        category: item?.category,
                        type: item?.type,
                        region: item?.region,
                        neighbourhood: item?.neighbourhood,
                        location: { x: item?.location?.x, y: item?.location?.y, z: null },
                        lat: item?.location?.y,
                        lng: item?.location?.x
                    }
            })
            result = result.filter(function (e) {
                return e; // Returns only the truthy values
            });
            response({ count: result.length, items: result })

        }).catch(err => {
            log.red("NESHAN searchAddress error", err)

            error("خطای در دریافت ادرس از سرور های نشان رخ داده است")
        });
}

function geocoding(searchCity, searchTerm, response, error) {

    var url = `https://api.neshan.org/v6/geocoding?address=${searchCity + " " + searchTerm}`;
    //urlencode the url
    url = encodeURI(url);
    log.cyan(url)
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
                response({ lat, lng })
            } else {
                error("موقعیت آدرس مورد نظر یافت نشد")
            }

        }).catch(err => {
            log.red("NESHAN geoCoding error1", err)
            error("خطای در دریافت ادرس از سرور های نشان رخ داده است")
        });
}

function direction(addresses, response, error) {
    if (addresses.length == 1) {
        var returnValue = {
            status: false,
            msg: 'موقعیت مقصد مشخص نیست'
        }
        return error(returnValue)
    }

    //making the url
    var origin = addresses[0].lat + "," + addresses[0].lng;
    var destination = addresses[addresses.length - 1].lat + "," + addresses[addresses.length - 1].lng;
    var waypoints = undefined;
    if (addresses.length > 2) {
        for (var i = 1; i < addresses.length - 1; i++) {
            waypoints += addresses[i].lat + "," + addresses[i].lng + "|";
        }
        waypoints = origin.substring(0, origin.length - 1);
    }
    //urlencode the url
    var url = encodeURI("https://api.neshan.org/v4/direction");
    var params = {
        timeout: 15000,
        params: {
            type: 'car',
            origin: origin,
            destination: destination,
            //waypoints: waypoints,
            avoidTrafficZone: false,
            avoidOddEvenZone: false,
            alternative: true
        },
        headers: {
            'Api-Key': process.env.NESHAN_KEY
        },
        proxy: proxy.proxy()

    };

    axios.get(url, params)
        .then(res => {
            var routes = res?.data?.routes
            if (routes.length > 0) {
                var routePath = routes[0]?.overview_polyline?.points
                var legs = []
                var totalDistance = 0
                var totalDuration = 0
                var totalTraffic = 0
                for (var i = 0; i < routes[0]?.legs.length; i++) {
                    var summary = routes[0]?.legs[0]?.summary
                    var distance = routes[0]?.legs[0]?.distance?.value
                    totalDistance += distance;
                    var distanceStr = routes[0]?.legs[0]?.distance?.text

                    var duration = routes[0]?.legs[0]?.duration?.value
                    totalDuration += duration;

                    var durationStr = routes[0]?.legs[0]?.duration?.text
                    var traffic = duration - (distance * 3600 / 50000)
                    traffic = Math.round(traffic)
                    var trafficStr = 'بدون ترافیک'
                    if (traffic > 0)
                        trafficStr = Math.ceil(traffic / 60) + ' دقیقه'
                    else
                        traffic = 0
                    totalTraffic += traffic;

                    var steps = routes[0]?.legs[0]?.steps
                    var leg = {
                        summary,
                        distance,
                        distanceStr,
                        duration,
                        durationStr,
                        traffic,
                        trafficStr,
                        steps,
                    }
                    legs.push(leg)
                }
                var returnValue = {
                    routePath,
                    legs,
                    distance: totalDistance,
                    distanceStr: (Math.round(totalDistance / 1000 * 100) / 100).toFixed(2) + ' کیلومتر',

                    duration: totalDuration,
                    durationStr: Math.ceil(totalDuration / 60) + ' دقیقه',

                    traffic: totalTraffic,
                    trafficStr: Math.ceil(totalTraffic / 60) + ' دقیقه',
                    status: true,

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
            log.red("NESHAN direction error")

            error(returnValue)
        });
}


module.exports = {
    calcDistance: calcDistance,
    location2Address: location2Address,
    searchAddress: searchAddress,
    direction: direction,
    geocoding: geocoding,
    calcDistanceAsync: calcDistanceAsync
}


