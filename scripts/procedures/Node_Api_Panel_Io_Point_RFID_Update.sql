Create procedure [dbo].[Node_Api_Panel_Io_Point_RFID_Update]
@smartCode bigInt
,@stCode int
,@userCode int

AS
BEGIN
	
	declare @RFID varchar(20) = null
	select  top 1 @RFID = RFID from  tblRFIDLogs where stCode = @stCode 
	order by saveTime desc

	update drivers set RFID =@RFID where ParNO = @smartCode
	select 1 as status,'با موفقیت به روز شد' as msg

 end     
	

