CREATE PROCEDURE [dbo].[Node_Api_Panel_Trip_Edit]
@originAddr VARCHAR (200), @d1Address VARCHAR (200), @custName VARCHAR (50)='', @telNumber VARCHAR (11)='', @mobile VARCHAR (11)='', @userCode INT=0, @tripCode INT, @originSt INT, @d1StCode INT, @dynamicDesc VARCHAR (200)
AS
BEGIN
    DECLARE @stCode AS INT;
    DECLARE @moshcode AS INT;
    DECLARE @carType AS INT;
    DECLARE @EshCode AS INT;
    SELECT @moshcode = moshcode,
           @stCode = stCode,
           @carType = CarType,
           @EshCode = EshCode
    FROM   Contacts
    WHERE  ContId = @tripCode;
    UPDATE Contacts
    SET    maghsad = @d1Address,
           St3     = @d1StCode,
           sharh   = @dynamicDesc
    WHERE  ContId = @tripCode;
    UPDATE Moshtarek
    SET    MoshTel  = @telNumber,
           MoshZone = @mobile,
           MoshName = isnull(@custName, '')
    WHERE  MoshId = @moshcode;
    UPDATE tblSupportRequest
    SET    finishedTime = getDate(),
           opCode       = @userCode
    WHERE  tripCode = @tripCode
           AND driverCode IS NULL;
    -- exec dbo.Node_Api_Operator_Trip_ChangeStCode
    -- @opCode = @userCode,
    -- @tripCode =@tripCode,
    -- @stCode =@originSt,
    -- @newAddr=@originAddr
    SELECT 1 AS status,
           'فرم با موفقیت ویرایش گردید' AS msg;
END