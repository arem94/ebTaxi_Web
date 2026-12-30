Create proc [dbo].[Node_Api_Panel_Setting_Operator]
@userCode int
as
Begin

	
	select 
	opAppLastVersion ,
	opAppLastActiveVersion,
	opAppDownloadLink,
	canEditOriginStWithCode
	from savabet

end