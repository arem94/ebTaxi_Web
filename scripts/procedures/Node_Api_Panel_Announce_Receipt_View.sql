create proc [dbo].[Node_Api_Panel_Announce_Receipt_View]
@userCode int
as
begin
    select 
	Fid as id
	,CarCode as driverCode
	,saveDate
	,saveTime
	,amount
	,kartNo
	,peyGirCode
	,replyStatus
	,dbo.GetDriverCredit(CarCode,Khodrocode) as driverCredit
	,Khodrocode as carCode
	,dbo.GetCurrencyUnit() as currencyUnit
	 from FishElamVariz
     where ReplyStatus=0

end




