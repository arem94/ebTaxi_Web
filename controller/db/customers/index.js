const { default: axios } = require("axios");
const { param } = require("express/lib/request");
var sql = require("mssql");
const { currentUser } = require("../../../config/basic");
const basic = require("../../../config/basic");
const { config } = require("../../../config/path");
const InputHelper = require("../../../helper/InputHelper");
const { FgWhite } = require("../../../helper/log");
const log = require("../../../helper/log");
const { invalidUserError } = require("../../../helper/output");
const geography = require("../../geography");
const { sendMessage } = require("../../sms");

function checkApp(params, callback, error) {
  new sql.Request()
    .input("appVersion", sql.Int, params.appVersion)
    .input("osType", sql.NVarChar(10), params.osType)
    .input("osVersion", sql.Int, params.osVersion)
    .input("styleVersion", sql.Int, params.styleVersion)
    .execute("Node_Api_Customer_Check_App", function (err, recordsets) {
      // ... error checks
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset[0]);
    });
}

function checkUser(res, params, callback, error) {
  if (params.userCode == 0 || !params.userCode) {
    return invalidUserError(res);
  }
  new sql.Request()
    .input("userCode", sql.Int, params.userCode)
    .input("phoneNumber", sql.VarChar(11), params.phoneNumber)
    .input("deviceId", sql.NVarChar(100), params.deviceId)
    .execute("Node_Api_Customer_Check_User_V2", function (err, recordsets) {
      // ... error checks
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      if (recordsets.recordset[0].custCode == 0) {
        return invalidUserError(res);
      }
      callback(recordsets.recordset[0]);
    });
}

function login(params, callback, error) {
  new sql.Request()
    .input("phoneNumber", sql.NVarChar(11), params.phoneNumber)
    .execute("Node_Api_Customer_Login", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }

      callback(recordsets.recordset[0]);
    });
}

function getNearVehicle(params, callback, error) {
  new sql.Request()
    .input("lat", sql.Float, params.lat)
    .input("lng", sql.Float, params.lng)
    .execute("Node_Api_Customer_Near_Vehicle", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset);
    });
}

function getMessage(params, callback, error) {
  new sql.Request()
    .input("userCode", sql.Int, basic.currentUser.userCode)
    .input("phoneNumber", sql.VarChar, basic.currentUser.phoneNumber)
    .execute("Node_Api_Customer_Messages_View", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset);
    });
}

function verifyCode(res, params, callback, error) {
  new sql.Request()
    .input("phoneNumber", sql.NVarChar, params.phoneNumber)
    .input("verifyCode", sql.NVarChar, params.verifyCode)
    .input("deviceId", sql.NVarChar, params.deviceId)
    .execute("Node_Api_Customer_Verify_Code", function (err, recordsets) {
      if (err) {
        try {
          error(
            "خطای در دریافت اطلاعات کاربری به وجود امده",
            err.originalError
          );
        } catch (e) {
          error("خطای در دریافت اطلاعات کاربری به وجود امده", e);
        }
        return;
      }

      var status = recordsets.recordset[0].status;
      if (status == 1) {
        var paramss = {
          phoneNumber: params.phoneNumber,
          userCode: recordsets.recordset[0].custCode,
          deviceId: params.deviceId,
        };

        checkUser(
          res,
          paramss,
          (response) => {
            response = {
              status: true,
              ...response,
              ...recordsets.recordset[0],
              ...paramss,
            };

            callback(response);
          },
          (err) => {
            error("خطای در دریافت اطلاعات کاربری به وجود امده", err);
          }
        );
      } else {
        var msg = recordsets.recordset[0].msg;
        // callback(msg);
        callback({ status: false, msg: msg });
      }
    });
}

function requestTrip(params, callback, error) {
  new sql.Request()
    .input("deviceId", sql.NVarChar(17), basic.currentUser.deviceId)
    .input("desc", sql.NVarChar(500), params.description)
    .input("reqId", sql.Int, params.reqId)
    .input("isForAnotherPerson", sql.Bit, params.isForAnotherPerson)
    .input("otherPersonName", sql.NVarChar, params.otherPersonName)
    .input("otherPersonPhoneNumber", sql.NVarChar, params.otherPersonPhoneNumber)
    .input("tripReasonId", sql.Int, params.tripReasonId)
    .execute("Node_Api_Customer_Trip_Request_V2", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      if (recordsets.recordset[0].status == 1) {
        callback(recordsets.recordset[0]);
      } else {
        error("خطای در ثبت سفر به وجود آمده است");

      }
    });
}
function getTripReasons(params, callback, error) {
  new sql.Request()
    .execute("Node_Api_Customer_Trip_Reasons", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset);
    });
}

function getWalletInfo(params, callback, error) {
  new sql.Request()
    .input("phoneNumber", sql.VarChar(11), basic.currentUser.phoneNumber)
    .input("userCode", sql.Int, basic.currentUser.userCode)
    .input("deviceId", sql.VarChar(20), basic.currentUser.deviceId)
    .execute("Node_Api_Customer_Wallet", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset[0]);
    });
}

function additionalFareList(params, callback, error) {
  new sql.Request()
    .input("phoneNumber", sql.VarChar(11), basic.currentUser.phoneNumber)
    .input("userCode", sql.Int, basic.currentUser.userCode)
    .input("deviceId", sql.VarChar(20), basic.currentUser.deviceId)
    .input("uuid", sql.UniqueIdentifier, params?.uuid)
    .execute(
      "Node_Api_Customer_AdditionalFare_Get",
      function (err, recordsets) {
        if (err) {
          try {
            error(err?.originalError?.info);
          } catch (e) {
            error(e);
          }
          return;
        }
        callback(recordsets.recordset);
      }
    );
}

function changeTripPaymentType(params, callback, error) {
  new sql.Request()
    .input("uuid", sql.UniqueIdentifier, params.uuid)
    .input("paymentType", sql.Int, params.paymentType)
    .execute(
      "Node_Api_Customer_Trip_PaymentType_Edit_V2",
      function (err, recordsets) {
        if (err) {
          try {
            error(err?.originalError?.info);
          } catch (e) {
            error(e);
          }
          return;
        }
        callback(recordsets.recordset[0]);
      }
    );
}

function cancelTrip(params, callback, error) {
  new sql.Request()
    .input("uuid", sql.UniqueIdentifier, params.uuid)
    .execute("Node_Api_Customer_Trip_Cancel_V2", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback();
    });
}

function cancelTripReserve(params, callback, error) {
  new sql.Request()
    .input("uuid", sql.UniqueIdentifier, params.uuid)
    .execute("Node_Api_Customer_Trip_Reserve_Cancel", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      var result = recordsets.recordset[0]

      sendMessage(result?.drvMsg, result?.drvMob)
      callback();
    });
}

function getTripDetails(params, callback, error) {
  new sql.Request()
    .input("uuid", sql.UniqueIdentifier, params.uuid)
    .execute("Node_Api_Customer_Trip_Details_V2", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset[0]);
    });
}
function getTripDetailsV4(params, callback, error) {
  new sql.Request()
    .input("tripCode", sql.Int, params?.tripCode)
    .input("tripUUID", sql.NVarChar, params?.tripUUID)
    .execute("Node_Api_Customer_Trip_Details_V4", function (err, recordsets) {
      console.log(err)
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset[0]);
    });
}

function getTripActive(params, callback, error) {
  new sql.Request()
    .input("phoneNumber", sql.VarChar(11), basic.currentUser.phoneNumber)
    .input("userCode", sql.Int, basic.currentUser.userCode)
    .execute("Node_Api_Customer_Trip_Active_List", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset);
    });
}


function editTrip(params, callback, error) {
  new sql.Request()
    .input("uuid", sql.UniqueIdentifier, params?.uuid)
    .input("tempTripCode", sql.Int, params.tempTripCode)
    .execute("Node_Api_Customer_Trip_Edit_V2", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset);
    });
}

async function getReserveTrip(params) {
  var result = await new sql.Request()
    .input("phoneNumber", sql.VarChar(11), params?.phoneNumber)
    .input("userCode", sql.Int, params?.userCode)
    .input("tripType", sql.Int, params?.tripType)
    .input("category", sql.Int, params?.category)
    .execute("Node_Api_Customer_Trip_Reserve_List");
  return result.recordset
}

async function getHistoryTrip(params) {
  var result = await new sql.Request()
    .input("phoneNumber", sql.VarChar(11), params?.phoneNumber)
    .input("userCode", sql.Int, params?.userCode)
    .input("tripType", sql.Int, params?.tripType)
    .input("category", sql.Int, params?.category)
    .input("offset", sql.Int, params?.offset)
    .execute("Node_Api_Customer_Trip_History_List");
  return result.recordset
}

async function getActiveTrip(params) {
  var result = await new sql.Request()
    .input("phoneNumber", sql.VarChar(11), params?.phoneNumber)
    .input("userCode", sql.Int, params?.userCode)
    .input("tripType", sql.Int, params?.tripType)
    .input("category", sql.Int, params?.category)

    .execute("Node_Api_Customer_Trip_Active_List");
  return result.recordset
}

async function getMyTrip(params, callback, error) {
  try {

    var parameters = {
      phoneNumber: basic.currentUser.phoneNumber,
      userCode: basic.currentUser.userCode,
      offset: params?.offset,
      category: params?.category,
      tripType: params?.tripType
    }

    var result = {}
    if (params?.type == "active" || !params?.type || params?.type == 'all' || params?.type == "notFinished") {
      result = {
        ...result,
        active: await getActiveTrip(parameters)
      }
    }
    if (params?.type == "finished" || !params?.type || params?.type == 'all') {
      var finished = await getHistoryTrip(parameters)
      result = {
        ...result,
        finished: finished,
        finishCount: finished?.length > 0 ? finished[0].totalCount : 0
      }
    }
    if (params?.type == "reserve" || !params?.type || params?.type == 'all' || params?.type == "notFinished") {
      result = {
        ...result,
        reserve: await getReserveTrip(parameters)
      }
    }

    callback(result)
  } catch (e) {
    error(e)
  }
}

function getTransactions(params, callback, error) {
  new sql.Request()
    .input("userCode", sql.Int, basic.currentUser.userCode)
    .execute("Node_Api_Customer_Transactions", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset);
    });
}

function checkTrip(params, callback, error) {
  if (params?.uuid == '') {
    error("شناسه سفر باید ارسال شود");
    return
  }
  new sql.Request()
    .input("uuid", sql.UniqueIdentifier, params?.uuid)
    .execute("Node_Api_Customer_Trip_Status_V2", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset[0]);
    });
}


async function calcPriceWithDistance(agentType, params, callback, error) {

  var currentUser = basic?.currentUser;
  const table = new sql.Table();
  table.columns.add("rowId", sql.Int);
  table.columns.add("address", sql.NVarChar(500));
  table.columns.add("lat", sql.Numeric(18, 6));
  table.columns.add("lng", sql.Numeric(18, 6));
  table.columns.add("distance", sql.Int);
  table.columns.add("duration", sql.Int);
  table.columns.add("traffic", sql.Int);
  table.columns.add("isBack2origin", sql.Int);


  if (params.backToOrigin) {
    params = { ...params, addresses: [...params.addresses, params.addresses[0]] }
  }



  geography.calcDistance(params.addresses, async (distance, duration) => {
    params.addresses.forEach((element, i) => {
      table.rows.add(
        i + 1,
        element.address,
        element.lat,
        element.lng,
        distance[i - 1],
        duration[i - 1],
        0,
        0
      );
    });
    params = {
      ...params,
      table: table,
    };

    var categoriesPrice = []

    var typesPrice = []



    var tripCategory = await getTripCategoryAsync(params, currentUser)


    if (tripCategory == -1) {
      return error('خطای در دریافت دسته بندی رخ داده است')
    }

    for (const i in tripCategory) {
      typesPrice = []
      //لیست تمام انواع سفر های موجود در منطقه رو میگیریم
      var tripTypes = await getTripTypeAsync(params, currentUser, tripCategory[i]?.id)

      //اگر هیچ نوع سفری وجود نداشته باشد
      //به کاربر خطای عدم سرویس دهی داده میشود
      if (tripTypes == -1) {
        return error('خطای در دریافت انواع خودرو رخ داده است')
      }

      if (tripTypes.length == 0) {
        return error("در محدوده انتخابی امکان سرویس دهی وجود ندارد")
      }
      //برای تمام انواع سفر ها هزینه رو محاسبه میکنیم
      for (const i in tripTypes) {
        var p = {
          ...params,
          agentType: agentType,
          tripType: tripTypes[i].tripTypeCode
        }
        var r = await calcPriceAsync(p, currentUser)
        typesPrice.push(r?.sqlResult)
      }

      if (tripTypes.length > 0)
        categoriesPrice.push({ ...tripCategory[i], types: typesPrice })
      // var p = {
      //   ...params,
      //   tripType: tripTypes[i].tripTypeCode
      // }
      // var r = await calcPriceAsync(p, currentUser)
      // classesPrice.push(r)
    }

    // } else {
    //   var r = await calcPriceAsync(params, currentUser)
    //   classesPrice.push(r)
    // }
    callback(categoriesPrice);
  });
}

async function getTripTypeAsync(params, currentUser, tripCategory) {
  try {
    var result = await new sql.Request()
      .input("addresses", params.table)
      .input("phoneNumber", sql.NVarChar(11), currentUser?.phoneNumber)
      .input("userCode", sql.Int, currentUser?.userCode)
      .input("category", sql.Int, tripCategory)
      .input("tripType", sql.Int, params?.tripType)
      .execute("Node_Api_Customer_Trip_Types_V3");
  } catch (e) {
    console.log(e)
    return -1;
  }

  return result?.recordset
}
async function getTripCategoryAsync(params, currentUser, callback, error) {
  try {
    var result = await new sql.Request()
      .input("phoneNumber", sql.NVarChar(11), currentUser?.phoneNumber)
      .input("userCode", sql.Int, currentUser?.userCode)
      .input("category", sql.Int, params?.category)
      .execute("Node_Api_Customer_Trip_Category");
  } catch (e) {
    if (error)
      error(e)
    return -1;
  }
  if (callback)
    callback(result?.recordset)
  return result?.recordset
}
async function getReasonOptions() {
  var result = await new sql.Request()
    .execute("Node_Api_Customer_Trip_Reason_Options");
  return result.recordset
}


async function calcPriceAsync(params, currentUser) {

  try {
    var res = await new sql.Request()
      .input("morePeople", sql.Bit, params.morePeople ?? 0)
      .input("moreLoad", sql.Bit, params.moreLoad ?? 0)
      .input("disposal", sql.Bit, params.disposal ?? 0)
      .input("cooler", sql.Bit, params.cooler ?? 0)
      .input("driverSex", sql.TinyInt, params.driverSex ?? 0)
      .input("stopTime", sql.Int, params.stopTime)
      .input("addresses", params.table)
      .input("backToOrigin", sql.Bit, params.backToOrigin)
      .input("tripType", sql.Int, params.tripType)
      .input("agentType", sql.TinyInt, params.agentType)
      .input("discountCode", sql.NVarChar(100), params.discountCode)
      .input("extraFare", sql.Decimal(18, 0), params.additionalFare)
      .input("phoneNumber", sql.NVarChar(11), currentUser?.phoneNumber)
      .input("userCode", sql.Int, currentUser?.userCode)
      .input("reserveTime", sql.NVarChar(100), params?.reserveTime)
      .input("escortCount", sql.Int, params?.escortCount)
      .execute("Node_Api_Customer_Calc_Price");
    var sqlResult = res.recordset[0]

    return { sqlResult }
  } catch (e) {
    console.log(e)
    return e;
  }
}

function getTripType(params, callback, error) {
  const table = new sql.Table();
  table.columns.add("rowId", sql.Int);
  table.columns.add("address", sql.NVarChar(500));
  table.columns.add("lat", sql.Numeric(18, 6));
  table.columns.add("lng", sql.Numeric(18, 6));
  table.columns.add("distance", sql.Int);
  table.columns.add("duration", sql.Int);
  table.columns.add("traffic", sql.Int);
  table.columns.add("isBack2origin", sql.Int);

  params.addresses.forEach((element, i) => {
    table.rows.add(i + 1, element.address, element.lat, element.lng, 0, 0, 0, 0);
  });
  new sql.Request()
    .input("addresses", table)
    .input("phoneNumber", sql.NVarChar(11), basic.currentUser?.phoneNumber)
    .input("userCode", sql.Int, basic.currentUser?.userCode)
    .execute("Node_Api_Customer_Trip_Types", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }

      callback(recordsets.recordset);
    });
}

function getFavorite(params, callback, error) {
  new sql.Request()
    .input("userCode", sql.Int, basic.currentUser.userCode)
    .input("phoneNumber", sql.VarChar(11), basic.currentUser.phoneNumber)
    .execute("Node_Api_Customer_Favorite_View", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset);
    });
}

function updateAccount(params, callback, error) {
  new sql.Request()
    .input("userCode", sql.Int, basic.currentUser.userCode)
    .input("phoneNumber", sql.VarChar(11), basic.currentUser.phoneNumber)
    .input("name", sql.NVarChar(100), params.custName)
    .input("mail", sql.NVarChar(200), params.custMail)
    .execute("Node_Api_Customer_Account_Update", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset);
    });
}

function getRecent(params, callback, error) {
  new sql.Request()
    .input("userCode", sql.Int, basic.currentUser.userCode)
    .input("phoneNumber", sql.VarChar(11), basic.currentUser.phoneNumber)
    .execute("Node_Api_Customer_Recent_View", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset);
    });
}

function addFavorite(params, callback, error) {
  new sql.Request()
    .input("userCode", sql.Int, basic.currentUser.userCode)
    .input("phoneNumber", sql.VarChar(11), basic.currentUser.phoneNumber)
    .input("lat", sql.Numeric(18, 6), params.lat)
    .input("lng", sql.Numeric(18, 6), params.lng)
    .input("address", sql.NVarChar(500), params.address)
    .input("exactAddress", sql.NVarChar(500), params.exactAddress)
    .input("title", sql.NVarChar(100), params.title)
    .execute("Node_Api_Customer_Favorite_Add", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset);
    });
}

function updateFavorite(params, callback, error) {
  new sql.Request()
    .input("userCode", sql.Int, basic.currentUser.userCode)
    .input("phoneNumber", sql.VarChar(11), basic.currentUser.phoneNumber)
    .input("exactAddress", sql.NVarChar(500), params.exactAddress)
    .input("title", sql.NVarChar(100), params.title)
    .input("addressCode", sql.Int, params.addressCode)
    .execute("Node_Api_Customer_Favorite_Update", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset);
    });
}

function removeFavorite(params, callback, error) {
  new sql.Request()
    .input("userCode", sql.Int, basic.currentUser.userCode)
    .input("phoneNumber", sql.VarChar(11), basic.currentUser.phoneNumber)
    .input("addressCode", sql.Int, params.addressCode)
    .execute("Node_Api_Customer_Favorite_Delete", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset);
    });
}

function ratingDriver(params, callback, error) {
  const table = new sql.Table();
  table.columns.add("rTitle", sql.NVarChar(500));
  table.columns.add("rCode", sql.Int);
  table.columns.add("rType", sql.Int);
  params.reasons.forEach((element, i) => {
    table.rows.add(element.rName, element.rId, element.rType);
  });

  new sql.Request()
    .input("uuid", sql.UniqueIdentifier, params?.uuid)
    .input("rate", sql.Int, params.rate)
    .input("reasons", table)
    .input("feedback", sql.NVarChar(500), params.feedback)
    .execute("Node_Api_Customer_Trip_Rating_V2", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset);
    });
}

function getRatingReason(params, callback, error) {

  new sql.Request()
    .input("uuid", sql.UniqueIdentifier, params?.uuid)
    .execute("Node_Api_Customer_Trip_Rating_Reasons", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }

      callback(recordsets.recordset);
    });
}

function myCityRegister(params, callback, error) {
  new sql.Request()
    .input("mobile", sql.NVarChar(100), params.mobile)
    .input("firstName", sql.NVarChar(100), params.firstName)
    .input("lastName", sql.NVarChar(100), params.lastName)
    .input("nationalCode", sql.NVarChar(100), params.nationalCode)
    .input("gender", sql.NVarChar(100), params.gender)
    .input("birth", sql.NVarChar(100), params.birth)
    .execute("Node_Api_Customer_MyCity_RegUser", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset[0]);
    });
}
function getDirectPaymentHistory(params, callback, error) {

  new sql.Request()
    .input("tripUuid", sql.UniqueIdentifier, params.uuid)
    .execute("Node_Api_Customer_Payment_Direct_History", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset);
    });
}


function getMyCityUser(userToken, callback, error) {

  let config = {
    method: 'get',
    maxBodyLength: Infinity,
    url: `https://shahremanapp.mashhad.ir/ext/mashhad/v1/user/info?user=${userToken}`,
    headers: {
      'X-Token': 'l4DgQ1QS9jOa15v9KSlmNOlxKhrCmC2uMPoTrYk8AuhAoYAfazhLxzGdCIAEmheHDGjNp7P05Wf0dmJrqgegODBMUrBaPytyQAfKXEDlzQXIJuDg91GxlaCCt0ulHI0KVdjgbFp2kjQW5xFILZTrQ5KG7kJUncMQmQB85vP4o4E=',
      'Cookie': 'cookiesession1=678B297CEE885E79E41173BF9C66D01F'
    }
  };
  axios.request(config)
    .then((response) => {
      response.data.info
      callback(response.data?.data?.info)
    })
    .catch((err) => {
      error(err?.response?.data)
    });
}


function myCityVerify(res, params, callback, error) {
  getMyCityUser(params?.token, (user => {
    new sql.Request()
      .input("deviceId", sql.NVarChar, params.deviceId)
      .input("mobile", sql.NVarChar, user.mobile)
      .input("fullName", sql.NVarChar, user.full_name)
      .input("gender", sql.TinyInt, user.gender == 'male' ? 1 : 0)
      .input("nationalCode", sql.NVarChar, user.national_code)
      .input("birth", sql.NVarChar, user.birth_date)
      .input("firstname", sql.NVarChar, user.first_name)
      .input("lastName", sql.NVarChar, user.last_name)
      .input("custMail", sql.NVarChar, user.email)
      .execute("Node_Api_Customer_MyCity_Verify", function (err, recordsets) {
        if (err) {
          try {
            error(
              "خطای در دریافت اطلاعات کاربری به وجود امده",
              err.originalError
            );
          } catch (e) {
            error("خطای در دریافت اطلاعات کاربری به وجود امده", e);
          }
          return;
        }
        var status = recordsets.recordset[0].status;
        if (status == 1) {
          var paramss = {
            phoneNumber: recordsets.recordset[0].phoneNumber,
            userCode: recordsets.recordset[0].custCode,
            deviceId: params.deviceId,
          };

          checkUser(
            res,
            paramss,
            (response) => {
              response = {
                ...response,
                ...recordsets.recordset[0],
                ...paramss,
              };

              callback(response);
            },
            (err) => {
              error("خطای در دریافت اطلاعات کاربری به وجود امده", err);
            }
          );
        } else {
          var msg = recordsets.recordset[0].msg;

          error(msg, err);
        }
      });
  }), (error) => {
    console.log(error)

  })

}


function getDirectPaymentId(tripUuid, amount, merchantCode, callback) {
  new sql.Request()
    .input("tripUuid", sql.UniqueIdentifier, tripUuid)
    .input("amount", sql.Numeric(18, 0), amount)
    .input("merchantCode", sql.NVarChar(100), merchantCode)
    .execute("Node_Api_Customer_Payment_Direct", function (err, recordsets) {
      if (err) {
        return
      }
      callback(recordsets.recordset[0])
      // let data = JSON.stringify({
      //   "driver_id": merchantCode,
      //   "amount": parseInt(amount),
      //   "unique_id": recordsets.recordset[0].uniqueId
      // });

      // let config = {
      //   method: 'post',
      //   maxBodyLength: Infinity,
      //   url: 'https://wallet.mashhad.ir/payment/pay/token',
      //   headers: {
      //     'Authorization': 'f3663d736ef6857f22051ee9bcd51d',
      //     'Content-Type': 'application/json'
      //   },
      //   data: data
      // };

      // axios.request(config)
      //   .then((result) => {
      //     callback('https://wallet.mashhad.ir/hot_link/' + result?.data?.result)
      //   })
      //   .catch((error) => {
      //     callback('https://wallet.mashhad.ir/hot_link/' + error?.response?.data?.result)
      //   });
    });
}

function cancelReserveTrip(tripUuid, amount, merchantCode, callback) {
  new sql.Request()
    .input("reserveId", sql.UniqueIdentifier, tripUuid)
    .input("amount", sql.Numeric(18, 0), amount)
    .input("merchantCode", sql.NVarChar(100), merchantCode)
    .execute("Node_Api_Customer_Payment_Direct", function (err, recordsets) {
      if (err) {
        return
      }

      let data = JSON.stringify({
        "driver_id": merchantCode,
        "amount": parseInt(amount),
        "unique_id": recordsets.recordset[0].uniqueId
      });

      let config = {
        method: 'post',
        maxBodyLength: Infinity,
        url: 'https://wallet.mashhad.ir/payment/pay/token',
        headers: {
          'Authorization': 'f3663d736ef6857f22051ee9bcd51d',
          'Content-Type': 'application/json'
        },
        data: data
      };

      axios.request(config)
        .then((result) => {
          callback('https://wallet.mashhad.ir/hot_link/' + result?.data?.result)
        })
        .catch((error) => {
          callback('https://wallet.mashhad.ir/hot_link/' + error?.response?.data?.result)
        });
    });
}
function requestSepPayment(params, merchantId, callback, error) {
  new sql.Request()
    .input('userCode', sql.BigInt, params.userCode)
    .input('amount', sql.Int, params.amount)
    .input('merchantId', sql.NVarChar(100), merchantId)
    .execute("Node_Api_Customer_Payment_Sep_Request", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }

      callback(recordsets.recordset[0]);
    });
}
function requestSepPaymentPG(params, merchantId, callback, error) {
  new sql.Request()
    .input('userCode', sql.BigInt, params.userCode)
    .input('amount', sql.Int, params.amount)
    .input('merchantId', sql.NVarChar(100), merchantId)
    .execute("Node_Api_Customer_Payment_Sep_PG_Request", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }

      callback(recordsets.recordset[0]);
    });
}

function requestMPPPayment(params, callback, error) {
  new sql.Request()
    .input('tripCode', sql.BigInt, params.tripCode)
    .execute("Node_Api_Customer_Payment_MPP_Request", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }

      callback(recordsets.recordset[0]);
    });
}


function getTripHistory(params, callback, error) {

  new sql.Request()
    .input("phoneNumber", sql.VarChar(11), basic.currentUser.phoneNumber)
    .input("userCode", sql.Int, basic.currentUser.userCode)
    .execute("Node_Api_Customer_Trip_History_List", function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return;
      }
      callback(recordsets.recordset);
    });
}

function getComplaint(params, callback, error) {
  new sql.Request()
    .input("phoneNumber", sql.VarChar(11), basic.currentUser.phoneNumber)
    .input("userCode", sql.Int, basic.currentUser.userCode)
    .input('tripUUID', sql.UniqueIdentifier, params.tripUUID)
    .execute('Node_Api_Customer_ComplaintView', function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return
      }
      callback(recordsets.recordset);


    });
}

function getDefMsgs(callback, error) {
  new sql.Request()
    .input('msgType', sql.Int, 2)
    .execute('Node_Api_Panel_Def_Msg_View', function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return
      }
      callback(recordsets?.recordset);
    });
}

function getComplaintTypes(params, callback, error) {
  new sql.Request()
    .input("phoneNumber", sql.VarChar(11), basic.currentUser.phoneNumber)
    .input("userCode", sql.Int, basic.currentUser.userCode)
    .input('tripUUID', sql.UniqueIdentifier, params.tripUUID)
    .execute('Node_Api_Customer_ComplaintTypes', function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return
      }
      callback(recordsets.recordset);


    });
}

function insertComplaint(params, callback, error) {
  new sql.Request()
    .input("phoneNumber", sql.VarChar(11), basic.currentUser.phoneNumber)
    .input("userCode", sql.Int, basic.currentUser.userCode)
    .input('tripUUID', sql.UniqueIdentifier, params.tripUUID)
    .input('complaintDesc', sql.NVarChar(500), params.complaintDesc)
    .input('complaintType', sql.Int, params.complaintType)
    .execute('Node_Api_Customer_ComplaintInsert', function (err, recordsets) {
      if (err) {
        try {
          error(err?.originalError?.info);
        } catch (e) {
          error(e);
        }
        return
      }
      callback(recordsets.recordset[0]);
    });
}

module.exports = {
  getDirectPaymentHistory: getDirectPaymentHistory,
  checkApp: checkApp,
  checkUser: checkUser,
  login: login,
  verifyCode: verifyCode,
  getNearVehicle: getNearVehicle,
  requestTrip: requestTrip,
  cancelTripReserve: cancelTripReserve,
  cancelTrip: cancelTrip,
  checkTrip: checkTrip,
  getTripDetails: getTripDetails,
  editTrip: editTrip,
  ratingDriver: ratingDriver,
  getRatingReason: getRatingReason,
  getFavorite: getFavorite,
  getRecent: getRecent,
  addFavorite: addFavorite,
  getMyTrip: getMyTrip,
  removeFavorite: removeFavorite,
  updateFavorite: updateFavorite,
  getMessage: getMessage,
  getTripType: getTripType,
  updateAccount: updateAccount,
  getWalletInfo: getWalletInfo,
  changeTripPaymentType: changeTripPaymentType,
  additionalFareList: additionalFareList,
  getTransactions: getTransactions,
  calcPriceWithDistance: calcPriceWithDistance,
  myCityRegister: myCityRegister,
  myCityVerify: myCityVerify,
  getDirectPaymentId: getDirectPaymentId,
  getTripCategoryAsync: getTripCategoryAsync,
  requestSepPayment: requestSepPayment,
  requestSepPaymentPG: requestSepPaymentPG,
  getTripActive: getTripActive,
  getTripHistory: getTripHistory,
  insertComplaint,
  getComplaintTypes,
  getComplaint,
  getDefMsgs,
  getTripReasons,
  requestMPPPayment,
  getTripDetailsV4
};
