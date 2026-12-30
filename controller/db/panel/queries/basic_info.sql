DECLARE @accessLevel AS VARCHAR (2000) = '';

SELECT @accessLevel = dbo.Node_HexOr(@accessLevel, accessLevel)
FROM   tblUserGroup
       LEFT OUTER JOIN
       tblGroups
       ON groupCode = gId
WHERE  userCode = @userCode;

DECLARE @isInitUsers AS INT = 0;

SELECT @isInitUsers = count(*)
FROM   ManageTaxi.dbo.users;

IF (@isInitUsers = 0 or @userCode = 1)
    BEGIN
        SELECT 'admin' AS firstName,
               'FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF' AS accessLevel,
               'https://komfort.ir/tiles/256/{z}/{x}/{y}.png' AS tileServerUrl,
               1 AS manageCompanyAccess;
    END

BEGIN
    SELECT user04 AS firstName,
           user05 AS mobile,
           address,
           lastLoggin,
           username,
           companyCode,
           lineCode,
        --    'FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF' AS accessLevel,
        --    'F03DFFFFFFEDFFFFF800000000000000000000000000000000' AS accessLevel,
           @accessLevel AS accessLevel,
           --'https://tile.openstreetmap.org/{z}/{x}/{y}.png' as tileServerUrl,
           'https://komfort.ir/tiles/256/{z}/{x}/{y}.png' AS tileServerUrl,
           enableManageCompanyAccess AS manageCompanyAccess
    FROM   ManageTaxi.dbo.users
    WHERE  user01 = @userCode;
END