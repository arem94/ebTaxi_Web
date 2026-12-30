
const Rijndael = require('rijndael-js');
const padder = require('pkcs7-padding');
const crypto = require('crypto');
const rfc2898 = require('./rfc2898');

function code(keyPass,text){
    var plainText = Buffer.from(text); 
    var padded = padder.pad(plainText,16); //Use 32 = 256 bits block sizes
    var salt = crypto.randomBytes(16); //16 bytes IV
    var key = new rfc2898(keyPass,salt,1000).getBytes(16); //create key from receied key and random salt
    var iv = crypto.randomBytes(16); //16 bytes IV
    var cipher = new Rijndael(key, 'cbc'); //CBC mode
    var encrypted = cipher.encrypt(padded, 128, iv);
    var encryptedBuf = Buffer.from(encrypted); //convert to buffer
    var arr = [salt, iv, encryptedBuf];
    var concatBuf = Buffer.concat(arr);
    var result = concatBuf.toString("base64");


    return result;
}


function decode(keyPass,ciphertext){
    var bufferData = Buffer.from(ciphertext,'base64')

    var salt = bufferData.slice(0,16);
    var iv = bufferData.slice(16,32);
    var data = bufferData.slice(32);
    var key = new rfc2898(keyPass,salt,1000).getBytes(16); //create key from receied key and random salt
    var decipher = new Rijndael(key, 'cbc');
    var decryptedPadded = decipher.decrypt(data, 128, iv);
    //Remember to un-pad result
    var decrypted = padder.unpad(decryptedPadded, 16);
    var lastByte = decrypted.length-decrypted[decrypted.length-1]
    decrypted = decrypted.slice(0,lastByte);
    var cv = Buffer.from(decrypted)
    var clearText = cv.toString('utf8');
    return clearText;
}


function guidToBytes(guid) {
    var bytes = [];
    guid.split('-').map((number, index) => {
        var bytesInChar = index < 3 ? number.match(/.{1,2}/g).reverse() : number.match(/.{1,2}/g);
        bytesInChar.map((byte) => { bytes.push(parseInt(byte, 16)); })
    });
    return bytes
}

function toHexString(byteArray) {
    return Array.from(byteArray, function (byte) {
        return ('0' + (byte & 0xFF).toString(16)).slice(-2);
    }).join('')
}
function guid2hex(guid){
    var byteArray = guidToBytes(guid)
    var hex = toHexString(byteArray)
    return hex;
}


module.exports = {
    decode:decode,
    code : code
}



