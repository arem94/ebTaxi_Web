Create proc [dbo].[Node_Api_Panel_Setting_AutoFreeTrip_Update]
@companyCode int,
@autoFreeTripEnable int,
@userCode int
as
Begin
	update Savabet set  
	FreeService = @autoFreeTripEnable
	select ' به روز رسانی با موفقیت انجام شد' as msg ,1 as status
end



