Create proc [dbo].[Node_Api_Driver_Trip_SetArrived](@driverCode int,@tripCode int) 
as
begin
  
  declare @isArrived int = 0
  select @isArrived = 1 from Contacts
  left outer join Lastlatlon on taxicod = taxiCode
  where contid = @tripCode 
  and (dbo.DistanceFast(fromLat,fromLon,lat,lon) < 350
  or DATEDIFF(Second,sendTime,dbo.Node_2Time(getDate())) > 150
  or Presence = 1

  )

  order by contid desc

  if(@isArrived = 1)
  begin

	  exec [dbo].[Node_Api_Core_Customer_Trip_Status_Message_Send] @tripCode = @tripCode ,@tripStatus = 4;

	  declare @customerTel varchar(15)
	  declare @isInPerson int
	  declare @callCustomerNotifyEnable tinyint

	  select @callCustomerNotifyEnable = callCustomerNotifyEnable from  Savabet
	  select @customerTel = dbo.Node_NormalizePhone(moshTel),
			 @callCustomerNotifyEnable = case when arrivedTime is null and @callCustomerNotifyEnable = 1 then 1 else 0 end,
			 @isInPerson = Presence
	  from  Contacts left outer join Moshtarek on moshCode= moshId where contid = @tripCode
	  
	  if(@isInPerson = 1)
	  begin
		set @callCustomerNotifyEnable = 0
	  end
	  
	  select @callCustomerNotifyEnable as callCustomerNotifyEnable,@customerTel as customerTel,1 as status ,'' as msg

	 
	  update Contacts set arrivedTime = getdate() where contId = @tripCode and (arrivedTime is null or datediff(minute,seenTime,dbo.Node_2Time(getDate()))<5)

	  return 1
  
  end
  else
  begin
	select 0 as status ,'همکار گرامی با توجه به موقعیت شما هنوز به مبدا مسافر نرسیده اید لذا این دکمه فقط هنگام رسیدن به مسافر یا 3 دقیقه بعد از اعزام فعال میشود' as msg
	return 0
  end
  
end
