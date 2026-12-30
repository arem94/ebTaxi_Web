Create Proc [dbo].[Node_Api_Core_Driver_Auto_FinishedTrip]
as
begin
	--پایان خودکار پس از 20 دقیقه
	update Contacts set 
	MabSer = mabdef,Finished=1,Finishdate=dbo.FN_MiladiToShamsi(GETDATE())
		,FinishTime=convert(char(8),CONVERT(time,GETDATE()))
		,per=dbo.GetPercentTaxi(taxiCode,0) --  set percent driver by type of service and driver code --  درصد سرویس
		,MabDebit=dbo.GetDEbitPriceService(taxiCode) -- set const price cost for service  -- آبونمان ثابت به ازای هر سرویس
		,finishedBy = 0
	where contid in( 
		select contid from (
			select  datediff(Minute,dateAdd(second,duration+32000,arrivedTime),getDate()) as d,dateAdd(second,duration+32000,arrivedTime) as  ss,duration,arrivedTime,conttime,contid from  Contacts 
			left outer join tblTripPath on tripCode= contid 
			
			where status = 1 and isnull(Finished ,0) = 0 --and dateAdd(second,duration+1200,arrivedTime)
			and duration > 0
			and mabdef > 0
		) as a 
		where d >0
	)
	
end