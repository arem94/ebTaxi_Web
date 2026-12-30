
var proxy = () => {
    var proxy = {}
    if (process.env.PROXY_URL?.trim() != '') {
        proxy = {
            protocol: process.env.PROXY_PROTOCOL,
            host: process.env.PROXY_URL,
            port: process.env.PROXY_PORT
        }
        if (process.env.PROXY_USERNAME?.trim() != '') {
            proxy = {
                ...proxy,
                auth: {
                    username: process.env.PROXY_USERNAME,
                    password: process.env.PROXY_PASSWORD
                }
            }
        }
        return proxy
    }

}
module.exports = {
    proxy: proxy
}