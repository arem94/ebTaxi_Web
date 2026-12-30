Create Proc [dbo].[Node_Api_Core_Output_Call_List]
as
begin

	DECLARE @DeletedRecords TABLE (
		id int,
		ivrName NVARCHAR(200),
		phoneNumber NVARCHAR(50),
		driverCode int 
	);	
	
	DELETE FROM tblOutputCall
	OUTPUT deleted.id,deleted.ivrName,deleted.phoneNumber,deleted.driverCode
	INTO @DeletedRecords

	INSERT INTO ebLogs.dbo.tblOutputCall (ivrName, phoneNumber,driverCode,saveTime)
	SELECT ivrName, phoneNumber,driverCode,getDate() FROM @DeletedRecords;

	SELECT ivrName, phoneNumber FROM @DeletedRecords;

end



