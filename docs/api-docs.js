const fs = require('fs');
const path = require('path');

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

function extractApiDocs(filePath) {
    const content = fs.readFileSync(filePath, 'utf8');

    const regex = /\/\*\*([\s\S]*?)\*\//g;
    const apis = [];

    let match;

    while ((match = regex.exec(content)) !== null) {
        const comment = match[1];

        if (!/@api\s+/i.test(comment)) continue;

        const lines = comment
            .split('\n')
            .map(line => line.replace(/^\s*\*\s?/, '').trim())
            .filter(Boolean);

        const api = {
            method: null,
            path: null,
            summary: '',
            description: [],
            tag: '',
            parameters: []
        };

        lines.forEach(line => {
            let result;

            if ((result = line.match(/^@api\s+(GET|POST|PUT|PATCH|DELETE)\s+(.+)$/i))) {
                api.method = result[1].toUpperCase();
                api.path = result[2].trim();
            }

            else if ((result = line.match(/^@summary\s+(.+)$/i))) {
                api.summary = result[1].trim();
            }

            else if ((result = line.match(/^@description\s+(.+)$/i))) {
                // api.description = result[1].trim();
                api.description.push(result[1].trim());
            }
            else if ((result = line.match(/^@tag\s+(.+)$/i))) {
                api.tag = result[1].trim();
            }

            else if ((result = line.match(/^@param\s+([\w-]+)\s+([\w-]+)\s+([\w-]+)\s+(required|optional)(?:\s+\|\s+(.+))?$/i))) {

                const descriptionParts = (result[5] || '').split('|').map(x => x.trim());

                const description = descriptionParts.shift() || '';

                const options = {};

                descriptionParts.forEach(item => {
                    const [key, ...value] = item.split('=');

                    if (key && value.length) {
                        options[key.trim()] = value.join('=').trim();
                    }
                });

                api.parameters.push({
                    in: result[1],
                    name: result[2],
                    type: result[3],
                    required: result[4].toLowerCase() === 'required',
                    description,
                    ...options
                });
            }
        });

        if (api.method && api.path) {
            apis.push(api);
        }
    }

    return apis;
}

function generateApiList(routePath) {
    const files = getJsFiles(routePath);

    return files.flatMap(file => extractApiDocs(file));
}
function generateOpenApiPaths(apiList) {
    const paths = {};

    const typeMap = {
        string: 'string',
        int: 'integer',
        integer: 'integer',
        number: 'number',
        object: 'object',
        array: 'array',

        boolean: 'boolean'
    };

    apiList.forEach(api => {
        if (!paths[api.path]) {
            paths[api.path] = {};
        }

        const parameters = [];
        const bodyProperties = {};
        const requiredBodyFields = [];

        api.parameters.forEach(param => {
            const schema = {
                type: typeMap[param.type.toLowerCase()] || 'string'
            };

            if (param.example !== undefined) {
                schema.example = param.example;
            }

            if (param.default !== undefined) {
                schema.default = param.default;
            }

            if (param.in === 'body') {
                bodyProperties[param.name] = {
                    ...schema,
                    description: param.description
                };

                if (param.required) {
                    requiredBodyFields.push(param.name);
                }
            } else {
                parameters.push({
                    in: param.in,
                    name: param.name,
                    required: param.in === 'path' ? true : param.required,
                    description: param.description,
                    schema
                });
            }
        });

        const operation = {
            summary: api.summary,
            description: api.description?.map(item => item).join(' \n\n ') || '',
            tags: api.tag ? [api.tag] : [],
            parameters,
            responses: {
                200: {
                    description: 'درخواست موفق'
                },
                400: {
                    description: 'درخواست نامعتبر'
                },
                500: {
                    description: 'خطای سرور'
                }
            }
        };

        if (Object.keys(bodyProperties).length > 0) {
            operation.requestBody = {
                required: requiredBodyFields.length > 0,
                content: {
                    'application/json': {
                        schema: {
                            type: 'object',
                            properties: bodyProperties,
                            ...(requiredBodyFields.length > 0 && {
                                required: requiredBodyFields
                            })
                        }
                    }
                }
            };
        }

        paths[api.path][api.method.toLowerCase()] = operation;
    });

    return paths;
}
module.exports = {
    getJsFiles,
    extractApiDocs,
    generateApiList,
    generateOpenApiPaths
};