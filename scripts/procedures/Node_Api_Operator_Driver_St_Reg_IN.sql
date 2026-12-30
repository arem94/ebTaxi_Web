Create proc [dbo].[Node_Api_Operator_Driver_St_Reg_In] 
@stCode int = 0,
@driverCode int = 0,
@opCode int
as
begin
	select top 20 stationCode,strInDate,strInTime,strOutDate,strOutTime,
	stationCode stCode,
	--dbo.Node_TurnOrderAtTimeByStRId(StRid) as driverTurn,
	concat(case when reasonTurn = 2 then 'بازگشت در زمان مجاز'
		when reasonTurn = 5 or reasonTurn = 9 or reasonTurn = 8 or reasonTurn = 10 then 'بازگشت به خاطر لغو سفر'
		when reasonTurn = 6  or reasonTurn = 7 then concat('جابجای توسط اپراتور :',opChangeTurn)

		else 'ثبت توسط راننده' end , ' - ' ,StrIndate)
		as enterTypeStr,
		isnull(exitTypeDesc,concat('',exitType)) as exitTypeStr,
	TaxiCode as driverCode
	from StRegister
	left outer join tblExitTypes on exitType = exitTypeId
	where (isnull(@stCode,0) = 0 or StationCode = @stCode )

	and (isnull(@driverCode,0) = 0 or taxiCode = @driverCode)
	--and StrOutDate is not null
	order by stRId desc
end