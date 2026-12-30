
var fs = require('fs');
const path = require('path');
const sql = require('mssql')
const { red, green, blue } = require('./../helper/log')

async function readFiles(dirname, tryAlter) {
  if (fs.existsSync(dirname)) {
    var stats = fs.statSync(dirname)
    if (stats.isFile()) {
      var scripts = fs.readFileSync(dirname, { encoding: 'utf8', flag: 'r' })
      scripts = await splitScriptByGo(scripts);
      for await (const script of scripts) {
        await executeScript(script, tryAlter)
      }
    } else if (stats.isDirectory()) {
      const data = fs.readdirSync(dirname);
      for (const filename of data) {
        await readFiles(path.join(dirname, filename), tryAlter);
      }
    }
  }
}

async function migrateSQL() {
  blue('start exec scripts ...')
  await readFiles('./scripts/drop/', false)
  await readFiles('./scripts/tables/', false)
  await readFiles('./scripts/types/', false)
  await readFiles('./scripts/jobs/', false)
  await readFiles('./scripts/functions/', true)
  await readFiles('./scripts/procedures/', true)
  await readFiles('./scripts/triggers/', true)
  green('script complate exec :)')

}

async function execProcedures(scriptName, tryAlter) {
  await readFiles('./scripts/procedures/' + scriptName, tryAlter)
}
async function execFunctions(scriptName, tryAlter) {
  await readFiles('./scripts/functions/' + scriptName, tryAlter)
}
async function execTable(scriptName, tryAlter) {
  await readFiles('./scripts/tables/' + scriptName, tryAlter)
}

async function splitScriptByGo(script) {
  var regEx = new RegExp(/^(?!--)\s*go(?!\w)/, "gim");
  var scriptArray = script.split(regEx)
  return scriptArray;
}

function create2alter(script) {
  var searchMask = "create";
  var regEx = new RegExp(searchMask, "i");
  var replaceMask = "alter";
  script = script.replace(regEx, replaceMask);
  return script;
}

async function executeScript(script, tryAlter) {
  try {
    await sql.query(script)
    showSuccessMessage(script)
    return true
  } catch (e) {
    if (tryAlter) {
      return await tryAlterScript(script)
    } else {

      showErrorMessage(script, e.message)
      return false
    }

  }
}

async function tryAlterScript(script) {
  try {

    var alterScript = create2alter(script)
    await sql.query(alterScript)
    showSuccessMessage(alterScript)
    return true
  } catch (e) {
    showErrorMessage(script, e.message)
    return false
  }
}

function showSuccessMessage(script) {
  try {
    let words = script.match(/("[^"]+"|[^"\s]+)/g);
    // green('SUCCESS', words[0] + " " + words[1] + " " + words[2])
  } catch (e) {

  }
}

function showErrorMessage(script, errMessage) {

  try {
    if (errMessage?.includes('There is already an object named'))
      return
    if (errMessage?.includes('Column names in each table must be unique.'))
      return
    if (errMessage?.includes('already exists'))
      return
    if (errMessage?.includes('Could not create constraint or index'))
      return
    if (errMessage?.includes('Cannot insert duplicate key in'))
      return
    if (errMessage?.includes('ambiguous or the claimed @objtype (COLUMN) is wrong'))
      return
    if (errMessage?.includes('because it does not exist or you do not have permission.') && errMessage.includes('Cannot drop the'))
      return
    let words = script.match(/("[^"]+"|[^"\s]+)/g);
    red('ERROR', words[0] + " " + words[1] + " " + words[2])

    blue('     ', errMessage)
  } catch (e) {
    console.log(errMessage, e)
  }
}

module.exports = {
  migrateSQL: migrateSQL,
  execProcedures: execProcedures,
  execTable,
  execFunctions,
  executeScript
}