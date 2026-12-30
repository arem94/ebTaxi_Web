const crypto = require('crypto');
const algorithm = 'aes-256-cbc'; //Using AES encryption
//GCM
const _key = '51e388f50148c88150c17539636840c2197aae582a7ff6e84639edd18151d673'
// const key = crypto.randomBytes(32);
const _iv = '7efbf83d240147f3971ed44c8cbc7509'
// const iv = crypto.randomBytes(16);

function generateKey(key){
   var k = Buffer.from(_key, 'hex')
   if (key) {
      var t = key.substring(0, 32)
      if (key.length < 32) {
         t = (key + _key).substring(0, 32)
      }
      k = Buffer.from(t, 'utf-8');
   }
   return k
}
function getRandomKey(size){
   return crypto.randomBytes(size).toString('hex')
}


//Encrypting text
async function encryptText(text, key) {
  
   let cipher =  crypto.createCipheriv(algorithm,  generateKey(key), Buffer.from(_iv, 'hex'));
   let encrypted = cipher.update(text.toString());
   encrypted = Buffer.concat([encrypted, cipher.final()]);
   return encrypted.toString('hex');
}

// Decrypting text
async function decryptText(text, key) {
   try {
      let encryptedText = Buffer.from(text, 'hex');
      let decipher = crypto.createDecipheriv(algorithm,  generateKey(key), Buffer.from(_iv, 'hex'));
      let decrypted = decipher.update(encryptedText);
      decrypted = Buffer.concat([decrypted, decipher.final()]);
      return decrypted.toString();
   } catch (e) {
      return undefined;
   }
}


module.exports = {
   encryptText: encryptText,
   decryptText: decryptText,
   getRandomKey:getRandomKey
}

