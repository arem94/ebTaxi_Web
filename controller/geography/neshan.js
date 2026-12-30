const axios = require('axios');
const proxy = require('../../config/proxy');
const log = require('../../helper/log');
const { fa2En, number2PersianText } = require('../../helper/numberHelper');
const { param } = require('express/lib/request');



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
    // return response('')

    var url = `https://api.neshan.org/v2/reverse?lat=${lat}&lng=${lng}`;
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
        .then(data => {

            if (data.data?.addresses) {
                if (data.data?.addresses[0].formatted.length < 1)
                    error('ادرس یافت نشد')
                else
                    // response(data.data?.addresses[0].formatted)
                    response((data.data?.city ? data.data?.city + '،' : '') + ' ' + data.data?.addresses[0].formatted)
            } else {
                var address = (data.data?.city ? data.data?.city + '،' : '') + ' ' + data.data?.neighbourhood
                response(address.trim())

            }
        }).catch(err => {
            log.red("NESHAN loc2address error")

            error("خطای در دریافت ادرس از سرور های نشان رخ داده است")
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


// function searchAddress(lat, lng, searchTerm, searchCity, response, error) {

//     var url = `http://localhost:1001/geo/search-address/${searchTerm}`;
//     //urlencode the url
//     url = encodeURI(url);
//     var params = {
//         timeout: 15000,

//         // headers: {
//         //     'Api-Key': process.env.NESHAN_KEY
//         // },
//         proxy: proxy.proxy()

//     };

//     axios.get(url, params)
//         .then(res => {

//             var result = res?.data?.list?.map((item) => {
//                 return {
//                     address: fa2En(item.name_norm),
//                     title: item?.name_norm,
//                     category: item?.phrase,
//                     type: item?.type,
//                     region: item?.phrase,
//                     neighbourhood: item?.phrase,
//                     location: { x: item?.lng, y: item?.lat, z: null },
//                     lat: item?.lat,
//                     lng: item?.lng
//                 }
//             })
//             result = result.filter(function (e) {
//                 return e; // Returns only the truthy values
//             });
//             response({ count: result.length, items: result })

//         }).catch(err => {
//             log.red("NESHAN searchAddress error", err)

//             error("خطای در دریافت ادرس از سرور های نشان رخ داده است")
//         });
// }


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
    var waypoints = '';
    if (addresses.length > 2) {
        var list = []
        for (var i = 1; i < addresses.length - 1; i++) {
            list.push(addresses[i].lat + "," + addresses[i].lng)
        }
        waypoints = list.join('%7C')
    }


    let config = {
        timeout: 15000,
        method: 'get',
        maxBodyLength: Infinity,
        url: `https://api.neshan.org/v4/direction?type=car&origin=${origin}&destination=${destination}&waypoints=${waypoints}&alternative=true`,
        headers: {
            'Api-key': process.env.NESHAN_KEY_DIRECTION ? process.env.NESHAN_KEY_DIRECTION : process.env.NESHAN_KEY
        },
        proxy: proxy.proxy()
    };

    axios.request(config)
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
            log.red("NESHAN direction error", err)
            error(returnValue)
        });


}

async function directionBestAsync(addresses, isRetry) {

    if (addresses.length == 1) {
        var returnValue = {
            status: false,
            msg: 'موقعیت مقصد مشخص نیست'
        }
        return error(returnValue)
    }

    //making the url
    var origin = addresses[0]?.lat + "," + addresses[0]?.lng;
    var destination = addresses[addresses.length - 1]?.lat + "," + addresses[addresses.length - 1]?.lng;
    var waypoints = '';
    if (addresses.length > 2) {
        var list = []
        for (var i = 1; i < addresses.length - 1; i++) {
            list.push(addresses[i].lat + "," + addresses[i].lng)
        }
        waypoints = list.join('%7C')
    }


    let config = {
        timeout: 15000,
        method: 'get',
        maxBodyLength: Infinity,
        url: `https://api.neshan.org/v4/direction?type=car&origin=${origin}&destination=${destination}${waypoints == '' ? '' : '&waypoints='}${waypoints}&alternative=true`,
        headers: {
            'Api-key': process.env.NESHAN_KEY_DIRECTION ? process.env.NESHAN_KEY_DIRECTION : process.env.NESHAN_KEY
        },
        proxy: proxy.proxy()
    };
    try {

        var res = await axios.request(config)

        var routes = res?.data?.routes
        if (routes.length > 0) {
            //بهینه ترین مسیر
            // var route = routes[0]

            //کوتاه ترین مسیر
            var route = routes.reduce((minRoute, currentRoute) => {
                // اطمینان از وجود legs و distance و value
                if (currentRoute.legs && currentRoute.legs.length > 0 &&
                    currentRoute.legs[0].distance && currentRoute.legs[0].distance.value !== undefined) {

                    // اگر minRoute هنوز تعیین نشده یا مسافت فعلی کمتر است
                    if (!minRoute || currentRoute.legs[0].distance.value < minRoute.legs[0].distance.value) {
                        return currentRoute;
                    }
                }
                return minRoute;
            }, null); // مقدار اولیه null است


            var routePath = route?.overview_polyline?.points
            var legs = []
            var totalDistance = 0
            var totalDuration = 0
            var totalTraffic = 0
            var totalSummary = ''

            for (var i = 0; i < route?.legs.length; i++) {
                var summary = route?.legs[i]?.summary
                var distance = route?.legs[i]?.distance?.value
                totalDistance += distance;
                var distanceStr = route?.legs[i]?.distance?.text
                var duration = route?.legs[i]?.duration?.value
                totalDuration += duration;

                var durationStr = route?.legs[i]?.duration?.text
                var traffic = duration - (distance * 3600 / 50000)
                traffic = Math.round(traffic)
                var trafficStr = 'بدون ترافیک'
                if (traffic > 0)
                    trafficStr = Math.ceil(traffic / 60) + ' دقیقه'
                else
                    traffic = 0
                totalTraffic += traffic;
                totalSummary = totalSummary + ' ' + summary;
                var steps = route?.legs[i]?.steps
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
                totalSummary: totalSummary,
                traffic: totalTraffic,
                trafficStr: Math.ceil(totalTraffic / 60) + ' دقیقه',
                status: true,

            }
            return returnValue
        } else {
            var returnValue = {
                status: false,
                msg: 'مسیری یافت نشد'
            }

            console.log('AM-NESHAN-1')
            return returnValue
        }

    } catch (e) {
        if (isRetry) {
            console.log('AM-NESHAN-2 retry', e)
            return await directionBestAsync(addresses, false)
        } else {
            var returnValue = {
                status: false,
                msg: 'مسیری یافت نشد'
            }
            console.log('AM-NESHAN-2', e)
            return returnValue
        }

    }
}

async function directionNearAsync(addresses, isRetry) {
    var [distances, durations] = await calcDistanceAsync(addresses)


    if (addresses.length == 1) {
        var returnValue = {
            status: false,
            msg: 'موقعیت مقصد مشخص نیست'
        }
        return error(returnValue)
    }

    //making the url
    var origin = addresses[0]?.lat + "," + addresses[0]?.lng;
    var destination = addresses[addresses.length - 1]?.lat + "," + addresses[addresses.length - 1]?.lng;
    var waypoints = '';
    if (addresses.length > 2) {
        var list = []
        for (var i = 1; i < addresses.length - 1; i++) {
            list.push(addresses[i].lat + "," + addresses[i].lng)
        }
        waypoints = list.join('%7C')
    }


    let config = {
        timeout: 15000,
        method: 'get',
        maxBodyLength: Infinity,
        url: `https://api.neshan.org/v4/direction/no-traffic?type=car&origin=${origin}&destination=${destination}${waypoints == '' ? '' : '&waypoints='}${waypoints}&alternative=true`,
        headers: {
            'Api-key': process.env.NESHAN_KEY_DIRECTION ? process.env.NESHAN_KEY_DIRECTION : process.env.NESHAN_KEY
        },
        proxy: proxy.proxy()
    };
    try {

        var res = await axios.request(config)

        var routes = res?.data?.routes
        if (routes.length > 0) {
            //بهینه ترین مسیر
            // var route = routes[0]

            //کوتاه ترین مسیر
            var route = routes.reduce((minRoute, currentRoute) => {
                // اطمینان از وجود legs و distance و value
                if (currentRoute.legs && currentRoute.legs.length > 0 &&
                    currentRoute.legs[0].distance && currentRoute.legs[0].distance.value !== undefined) {

                    // اگر minRoute هنوز تعیین نشده یا مسافت فعلی کمتر است
                    if (!minRoute || currentRoute.legs[0].distance.value < minRoute.legs[0].distance.value) {
                        return currentRoute;
                    }
                }
                return minRoute;
            }, null); // مقدار اولیه null است


            var routePath = route?.overview_polyline?.points
            var legs = []
            var totalDistance = 0
            var totalDuration = 0
            var totalTraffic = 0
            var totalSummary = ''

            for (var i = 0; i < route?.legs.length; i++) {
                var summary = route?.legs[i]?.summary
                var distance = route?.legs[i]?.distance?.value
                totalDistance += distance;
                var distanceStr = route?.legs[i]?.distance?.text
                var duration = durations[i]
                totalDuration += duration;

                var durationStr = Math.ceil(duration / 60) + ' دقیقه'
                //var traffic = duration - (distance * 3600 / 50000) + (duration /100*10) 
                var traffic = duration - route?.legs[i]?.duration?.value
                traffic = Math.round(traffic)
                var trafficStr = 'بدون ترافیک'
                if (traffic > 0)
                    trafficStr = Math.ceil(traffic / 60) + ' دقیقه'
                else
                    traffic = 0
                totalTraffic += traffic;
                totalSummary = totalSummary + ' ' + summary;
                var steps = route?.legs[i]?.steps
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
                totalSummary: totalSummary,
                traffic: totalTraffic,
                trafficStr: Math.ceil(totalTraffic / 60) + ' دقیقه',
                status: true,
            }
            return returnValue
        } else {
            var returnValue = {
                status: false,
                msg: 'مسیری یافت نشد'
            }

            console.log('AM-NESHAN-1')
            return returnValue
        }

    } catch (e) {
        if (isRetry) {
            console.log('AM-NESHAN-2 retry', e)
            return await directionNearAsync(addresses, false)
        } else {
            var returnValue = {
                status: false,
                msg: 'مسیری یافت نشد'
            }
            console.log('AM-NESHAN-2', e)
            return returnValue
        }

    }
}

async function direction_OSRM_NoTrafficAsync(addresses, isRetry) {

    var a = await axios.post(process.env.MICROSERVICE_PATH + ":1001/geo/direction", { addresses: addresses, type: 'drive' })
    var values = a.data
    return values

}


module.exports = {
    calcDistance: calcDistance,
    location2Address: location2Address,
    searchAddress: searchAddress,
    direction: direction,
    directionBestAsync: directionBestAsync,
    directionNearAsync: directionNearAsync,
    direction_OSRM_NoTrafficAsync: direction_OSRM_NoTrafficAsync,
    geocoding: geocoding,
    calcDistanceAsync: calcDistanceAsync
}


