const path = require('path');
const fs = require('fs');
const swaggerJsdoc = require('swagger-jsdoc');

const routePath = path.resolve(process.cwd(), 'routes');
const {
    generateApiList,
    generateOpenApiPaths
} = require('./api-docs');

const apiList = generateApiList(routePath);
const generatedPaths = generateOpenApiPaths(apiList);

function getJsFiles(dir) {
    let files = [];

    fs.readdirSync(dir, { withFileTypes: true }).forEach(item => {
        const fullPath = path.join(dir, item.name);

        if (item.isDirectory()) {
            files = files.concat(getJsFiles(fullPath));
        } else if (item.isFile() && item.name.endsWith('.js')) {
            files.push(fullPath);
        }
    });

    return files;
}
const docsPath = path.resolve(__dirname, 'schemas');

const options = {
    definition: {
        openapi: '3.0.3',
        info: {
            title: 'EB Taxi API',
            version: '1.0.0',
            description: 'مستندات API سامانه تاکسی'
        },
        servers: [
            {
                url: 'http://192.168.2.60:8081',
                description: 'Erfanian Server'
            }
        ],
        paths: generatedPaths

    },
    apis: [
        ...getJsFiles(routePath),
        ...getJsFiles(docsPath)
    ]
};

const openapiSpecification = swaggerJsdoc(options);
// const openapiSpecification = undefined;
module.exports = openapiSpecification;