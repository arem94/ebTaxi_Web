const express = require('express');
const router = express.Router();
const formidable = require('formidable');
var fs = require('fs');
const fileDB = require('../../../controller/db/files');
var enctypt = require('../../../helper/encrypt');
var output = require('../../../helper/output');
var pathFile = require('path');

router.get('/:streamId', (req, res, next) => {
    
    console.log("ssssssssssssss",req.params.streamId)
    fileDB.getFileFromDB(req.params.streamId, (result) => {
        try {
            res.status(200);
            res.set({
                'Cache-Control': 'no-cache',
                'Content-Type': result.ContentType,
                'Content-Length': result.fileSize,
                'Content-Disposition': 'attachment; filename=' + result.FileName
            });

            res.send(enctypt.decryptBuffer(result.FileData));

        } catch (e) {
            res.send(e)
        }
    }, (error) => {
        res.status(404).json(error);
    })
});

router.post('/', (req, res, next) => {
    let contentType = req.headers['content-type'] || 'application/octet';

    var dir = pathFile.resolve( './uploads');

    if (!fs.existsSync(dir)) {
        fs.mkdirSync(dir);
    }

    const form = formidable({ multiples: true, hash: true, uploadDir: pathFile.resolve('./uploads') });

    form.parse(req, (err, fields, files) => {
        if (err) {
            res.send(err);
            return;
        }

        var filePath = files.document.filepath;
        var fileName = files.document.originalFilename;
        var fileSize = files.document.size;

        fs.readFile(filePath, (err, data) => {
            var outputBuffer = enctypt.encryptBuffer(data);
            fileDB.insertFileToDB(fileName, contentType, outputBuffer, (result) => {
                output.response(req,res,result)
            }, (error) => {
                output.error(res,error,null,req)
            })
            fs.unlink(filePath, (err) => {
                if (err) throw err;
                console.log('File is Deleted')
            })
        })
    });
});

module.exports = router;
