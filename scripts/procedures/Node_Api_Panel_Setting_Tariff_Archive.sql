Create proc [dbo].[Node_Api_Panel_Setting_Tariff_Archive]
@userCode int,
@companyCode int,
@tId int

as
begin
	update CarClassTaximeter set archiveDate = getDate() where tId = @tId	
end

