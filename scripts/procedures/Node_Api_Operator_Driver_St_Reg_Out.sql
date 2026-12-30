Create proc [dbo].[Node_Api_Operator_Driver_St_Reg_Out] 
@stCode int = 0,
@driverCode int = 0,
@opCode int
as
begin
	select top 30 stationCode,strInDate,strInTime,strOutDate,strOutTime,
	concat(case when exitType = 0 then 'سفر' 
		 when exitType = 1 then 'خودش'
		 when exitType = 3 then 'نداشتن موقعیت'
	 	 when exitType = 10 then 'قبول نکردن سفر'
		 else '' end , ' - ' ,StrIndate) as exitTypeStr,

		
		 dbo.Node_TurnOrderAtTimeByStRId(StRid) as driverTurn,
		TaxiCode as driverCode
	from StRegister where (isnull(@stCode,0) = 0 or StationCode = @stCode )
	and (isnull(@driverCode,0) = 0 or taxiCode = @driverCode)
	--and StrOutDate is not null
	order by stRId desc
end