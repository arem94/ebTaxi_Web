function toBool(value) {
    var temp = false;
    if (value == 'true' || value == true || value == 1)
        temp = true;
    return temp;
}

module.exports = {
    toBool: toBool,
}