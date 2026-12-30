Create proc [dbo].[Node_Api_Panel_Companies_Archive]
@coCode int,
@companyCode int,
@userCode int

as
begin

	UPDATE [dbo].[Company]
	   SET [archiveTime] = GETDATE()	
	WHERE CoId = @coCode
	
end