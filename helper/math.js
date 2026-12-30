function random(min, max,callback) {  
    callback(Math.floor(
        Math.random() * (max - min) + min
      ));
    
}

module.exports = {
    random: random,
}