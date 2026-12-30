Create proc [dbo].[Node_Api_Panel_Setting_Operator_Update]
@userCode int,
@canEditOriginStWithCode Int,
@opAppDownloadLink VarChar(500),
@opAppLastActiveVersion Int,
@opAppLastVersion Int
as
Begin

	update Savabet set  
	opAppLastVersion =@opAppLastVersion,
	opAppLastActiveVersion = @opAppLastActiveVersion,
	opAppDownloadLink = @opAppDownloadLink,
	canEditOriginStWithCode = @canEditOriginStWithCode
	select ' به روز رسانی با موفقیت انجام شد' as msg ,1 as status
end


