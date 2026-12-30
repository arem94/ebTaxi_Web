const crypto = require('crypto');
const algorithm = 'aes-256-cbc'; //Using AES encryption
const key = crypto.randomBytes(32);
const iv = crypto.randomBytes(16);
const password = 'a9Aeo390j#5';

//Encrypting text
function encryptText(text) {
   let cipher = crypto.createCipheriv(algorithm, Buffer.from(key), iv);
   let encrypted = cipher.update(text);
   encrypted = Buffer.concat([encrypted, cipher.final()]);
   return { iv: iv.toString('hex'), encryptedData: encrypted.toString('hex') };
}

// Decrypting text
function decryptText(text) {
   let encryptedText = Buffer.from(text.encryptedData, 'hex');
   let decipher = crypto.createDecipheriv(algorithm, Buffer.from(key), iv);
   let decrypted = decipher.update(encryptedText);
   decrypted = Buffer.concat([decrypted, decipher.final()]);
   return decrypted.toString();
}



function encryptBuffer(buffer) {
   let cipher = crypto.createCipher(algorithm, password);
   var crypted = Buffer.concat([cipher.update(buffer), cipher.final()]);
   return crypted;
}

function decryptBuffer(buffer) {
   let decipher = crypto.createDecipher(algorithm, password);
   var dec = Buffer.concat([decipher.update(buffer), decipher.final()]);
   return dec;
}



module.exports = {
   encryptText: encryptText,
   decryptText: decryptText,
   encryptBuffer:encryptBuffer,
   decryptBuffer:decryptBuffer
}


// const crypto = require('crypto');
// const algorithm = 'aes-256-cbc'; //Using AES encryption
// const key = crypto.randomBytes(32);
// const iv = crypto.randomBytes(16);


// //Encrypting text
// function encrypt(text) {
//     let cipher = crypto.createCipheriv(algorithm, Buffer.from(key), iv);
//     let encrypted = cipher.update(text);
//     encrypted = Buffer.concat([encrypted, cipher.final()]);
//     return { iv: iv.toString('hex'), encryptedData: encrypted.toString('hex') };
//  }
 
//  // Decrypting text
//  function decrypt(text) {
//     let encryptedText = Buffer.from(text.encryptedData, 'hex');
//     let decipher = crypto.createDecipheriv(algorithm, Buffer.from(key), iv);
//     let decrypted = decipher.update(encryptedText);
//     decrypted = Buffer.concat([decrypted, decipher.final()]);
//     return decrypted.toString();
//  }




//  var crypto = require('crypto'),
//  algorithm = 'aes-256-ctr',
//  password = 'd6F3Efeq';

// function encryptBuffer(buffer){
// var cipher = crypto.createCipher(algorithm,password)
// var crypted = Buffer.concat([cipher.update(buffer),cipher.final()]);
// return crypted;
// }

// function decryptBuffer(buffer){

// var dec = Buffer.concat([decipher.update(buffer) , decipher.final()]);
// return dec;
// }

// var hw = encrypt(new Buffer("hello world", "utf8"))
// // outputs hello world
// console.log(decrypt(hw).toString('utf8'));



//  module.exports = {
//     encrypt:encrypt,
//     decrypt:decrypt
//  }