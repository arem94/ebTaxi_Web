Create proc [dbo].[Node_Api_Panel_Setting_Tariff_Archive_V2]
@userCode int,
@tariffCode int

as
begin
	update tblTariff set archiveTime = getDate() where tId = @tariffCode	
end