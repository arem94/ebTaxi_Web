var express = require('express')
var app = express()
var bodyParser = require('body-parser')
const rijndael = require('./rijndael')
const qs = require('qs')
const { default: axios } = require('axios')

//grpc require
var PROTO_PATH = "./samas.proto"
var grpc = require('@grpc/grpc-js');
var protoLoader = require('@grpc/proto-loader');

// parse application/x-www-form-urlencoded
app.use(bodyParser.urlencoded({ extended: false }))

// parse application/json
app.use(bodyParser.json())

var token = null



process.env.NODE_TLS_REJECT_UNAUTHORIZED = '0';

function getToken(callback, error) {
    if (token) {
        console.log('\n************************************************\n', "token from history : ", token.access_token, '\n')
        callback(token.access_token)
        return
    }

    var data = qs.stringify({
        grant_type: 'password',
        username: 'DolphinGasht',
        password: '5YA20k_tsS',
        scope: 'rpcServer SamasAPI',
        client_id: 'grpcClient',
        client_secret: 'grpc#Server_$3cr3t'
    });
    axios.request({
        url: 'https://isamas.moi.ir/connect/token',
        method: 'POST',
        headers: { 'content-type': 'application/x-www-form-urlencoded' },
        data: data,

    }).then(response => {
        token = response.data
        console.log('\n************************************************\n', "token : ", token.access_token, '\n')

        callback(token.access_token)
    }).catch(err => {
        if (err)
            error(err)
    })
}

function getKey(callback, error) {
    getToken(token => {
        axios.request({
            url: 'https://apisamas.moi.ir/key',
            method: 'GET',
            headers: { 'content-type': 'application/x-www-form-urlencoded', 'Authorization': 'Bearer ' + token },
        }).then(response => {
            console.log('\n************************************************\n', "hash key : ", response.data, '\n')
            callback(response.data)
        }).catch(err => {
            if (err) {
                error(err)
            }
        })
    }, eee => {
        error(eee)
    })

}




function getState(callback, error) {
    getToken(token => {
        axios.request({
            url: 'https://apisamas.moi.ir/api/State',
            method: 'GET',
            headers: { 'content-type': 'application/x-www-form-urlencoded', 'Authorization': 'Bearer ' + token },
        }).then(response => {
            callback(response.data)
        }).catch(err => {
            error(err)
        })
    }, error => {
        res.send(error)

    })

}


function getCity(TownId, callback, error) {
    getToken(token => {
        axios.request({
            url: 'https://apisamas.moi.ir/api/City/' + TownId,
            method: 'GET',
            headers: { 'content-type': 'application/x-www-form-urlencoded', 'Authorization': 'Bearer ' + token },
        }).then(response => {
            callback(response.data)
        }).catch(err => {
            error(err)
        })
    }, error => {
        res.send(error)

    })

}

function getTown(StateCode, callback, error) {
    getToken(token => {
        axios.request({
            url: 'https://apisamas.moi.ir/api/Town/' + StateCode,
            method: 'GET',
            headers: { 'content-type': 'application/x-www-form-urlencoded', 'Authorization': 'Bearer ' + token },
        }).then(response => {
            callback(response.data)
        }).catch(err => {
            error(err)
        })
    }, error => {
        res.send(error)

    })

}




app.post('/decrypt', (req, res) => {
    res.send(rijndael.decode('a040b061-f2c2-4e6a-a5ea-b140b2b0099e', req.body.chipertext));
})

app.get('/encrypt/:e', (req, res) => {
    getKey()
})



app.get('/state', (req, res) => {
    getState(result => {
        res.send(result)
    }, error => {
        res.send(error)
    })
})

app.get('/town', (req, res) => {
    getTown(11, result => {
        res.send(result)
    }, error => {
        res.send(error)
    })
})

app.get('/city', (req, res) => {
    getCity(158, result => {
        res.send(result)
    }, error => {
        res.send(error)
    })
})


app.get('/addDriver', (req, res) => {
    var driverInfo = {
        Name: 'امیررضا',
        LastName: 'عرفانیان مجدی',
        NationalCode: '0922683182',
        CellPhone: '09156193802',
        IsActive: true,
        CityId: 158
    }

    driverInfo = JSON.stringify(driverInfo);

    getKey(key => {
        var info = rijndael.code(key, driverInfo)
        addDriver(token, info, error => {
            if (error) {
                console.log("THIS IS SERVER ERROR: ", error)
                res.send(error)
                return
            }
            console.log("THIS IS SERVER RESPONSE: ", res1)
            res.send(res1)
        })
    }, err => {
        res.send(err)
    })


})

app.get('/sayHello', (req, res) => {
    getKey(key => {
        sayHello(token, (error, res1) => {
            if (error) {
                console.log("THIS IS SERVER ERROR: ", error)
                res.send(error)
                return
            }
            console.log("THIS IS SERVER RESPONSE: ", res1)
            res.send(res1)
        })
    }, err => {
        res.send("THIS IS SERVER..."+err)
    })
})



var packageDefinition = protoLoader.loadSync(
    PROTO_PATH,
    {
        keepCase: true,
        longs: String,
        enums: String,
        defaults: true,
        oneofs: true
    });

var grpPackage = grpc.loadPackageDefinition(packageDefinition).SamasServer;

function addDriver(token, driverInfo, callback) {
    var client = new grpPackage.SamasServer("wssamas.moi.ir", grpc.credentials.createInsecure(),{ "grpc.keepalive_timeout_ms": 15000});
    var metadata = new grpc.Metadata();
    metadata.add('Authorization', `Bearer ${token.access_token}`)

    client.Driver({ EncryptData: driverInfo }, metadata, callback)
}

function sayHello(token, callback) {

    // const rootCert = fs.readFileSync('path/to/root-cert');
    const channelCreds = grpc.credentials.createSsl();
    const metaCallback = (_params, callback) => {
        const meta = new grpc.Metadata();
        meta.add('Authorization', 'Bearer ' + token.access_token);
        callback(null, meta);
    }
    const callCreds = grpc.credentials.createFromMetadataGenerator(metaCallback);
    const combCreds = grpc.credentials.combineChannelCredentials(channelCreds, callCreds);
    
    var client = new grpPackage.SamasServer("wssamas.moi.ir",combCreds);
    var metadata = new grpc.Metadata();
    metadata.add('Authorization', 'Bearer ' + token.access_token)
    client.SayHello({ DateTimeRequest: new Date() }, callback)
}

// function sayHello1(callback) {
//     var client = new grpPackage.SamasServer("localhost:3798", grpc.credentials.createInsecure());
//     var metadata = new grpc.Metadata();
//     metadata.add('Authorization', 'Bearer eyJhbGciOiJSUzI1NiIsImtpZCI6IkF5eVZXWEs4UnMzeks5YjZmWm90V3ciLCJ0eXAiOiJhdCtqd3QifQ.eyJuYmYiOjE2NDAwNzE1MTcsImV4cCI6MTY0MDA3NTExNywiaXNzIjoiaHR0cHM6Ly9pc2FtYXMubW9pLmlyIiwiYXVkIjpbInJwY1NlcnZlciIsIlNhbWFzQVBJIl0sImNsaWVudF9pZCI6ImdycGNDbGllbnQiLCJzdWIiOiJiY2U1NmI0Yy05ZGIxLTQyNDctOWRiNi04ZjYxMDdlNzQwZWEiLCJhdXRoX3RpbWUiOjE2NDAwNzE1MTcsImlkcCI6ImxvY2FsIiwicHJlZmVycmVkX3VzZXJuYW1lIjoiRG9scGhpbkdhc2h0IiwibmFtZSI6Itiv2YTZgduM2YYg2q_YtNiqIiwicm9sZSI6IkNvbXBhbnkiLCJzY29wZSI6WyJycGNTZXJ2ZXIiLCJTYW1hc0FQSSJdLCJhbXIiOlsicHdkIl19.MHGHCWP8bKsy7V3o-37MdX7cpUfJSzigZD6CiqK3HyV-CjZgKvUKsqp-lhxGKfTiuNdsU-KdVnxYqm5qn9F09aChu5xLj6BilF8siJYKxDJbEy1QGIkHcW4WHaa795PHVycVooJm1YRURSHPBEAPMoi65jGUr-kmjAHH6TXnrvfhkDwuzr7HTPkLkjUG2rGLS6JDObeQw6EYL4iWj2CvNx4O-4GzB2QPzA_TPZI2ENK-NjBUNqAISqH-NKqDu-uRIgtIX0w5CpNnnAsytci30M277IXrU99IHCJT4zbEoUiHPG325iLMtnr2SfO_fqqSvr5bKBu_3xZf7vLyhuIr3A')
//     client.SayHello({ DateTimeRequest: new Date()}, metadata , callback)
// }

var port = process.env.PORT || 8082; // set our port

app.listen(port, () => {
    console.log(`server running at port ${port} ...`)
});



