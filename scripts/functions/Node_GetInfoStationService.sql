Create function [dbo].[Node_GetInfoStationService](
@serviceCode int
,@stationType tinyint=1 -- 1= source   2= dest1     3= dest2
,@serviceType tinyint=1 -- 1= with telephone  perioroty 
-- 2= with telephone  free  3= with custapp  perioroty  4= with custapp  free
,@driverCode int
,@carCode int
,@smartCode int

)
returns varchar(300)
as
begin
   declare @outPut varchar(300)=''
   declare @stCode int
   declare @stCodeStr varchar(10)
   declare @stName varchar(70)=''
   declare @address varchar(200)=''
   declare @selected int
   declare @addrlen int
   DECLARE @NewLineChar AS CHAR(2) = CHAR(13) + CHAR(10)
   if @stationType=1
   begin
     select @stCode=isnull(StCode,0),@address=moshaddr from Contacts 
	 left outer join Moshtarek on(MoshId=moshcode)
	 where contid=@serviceCode
   end
   else
   if @stationType=2
   begin
     select @stCode=isnull(stcode2,0),@address=maghsad from Contacts 
	-- left outer join Moshtarek on(MoshId=moshcode)
	 where contid=@serviceCode
   end
   else
   if @stationType=3
   begin
     select @stCode=isnull(St3,0),@address=maghsad2 from Contacts 
	-- left outer join Moshtarek on(MoshId=moshcode)
	 where contid=@serviceCode
   end

   if @serviceType=1 
   begin
     select top 1 @selected=isnull(viewStPeriorityAddrTel,1) from StationDefView
	 where @stCode>=fromStation and  @stCode<=toStation
	 and ((stType=1) or (@stationType=1 and stType=2) or (@stationType>1 and stType=3)  )
   end
   else
   if @serviceType=2 
   begin
     select top 1 @selected=isnull(viewStFreeAddrTel,1) from StationDefView
	 where @stCode>=fromStation and  @stCode<=toStation
	 and ((stType=1) or (@stationType=1 and stType=2) or (@stationType>1 and stType=3)  )
   end
   else
   if @serviceType=3 
   begin
     select top 1 @selected=isnull(viewStPeriorityAddrInt,1) from StationDefView
	 where @stCode>=fromStation and  @stCode<=toStation
	 and ((stType=1) or (@stationType=1 and stType=2) or (@stationType>1 and stType=3)  )
   end
   else
   if @serviceType=4 
   begin
     select top 1 @selected=isnull(viewStFreeAddrInt,1) from StationDefView
	 where @stCode>=fromStation and  @stCode<=toStation
	 and ((stType=1) or (@stationType=1 and stType=2) or (@stationType>1 and stType=3)  )
   end

   set @stCode=ISNULL(@stCode,0)
   set @address=ISNULL(@address,'')
   set @stCodeStr=cast(@stCode as varchar(10))
   if @stCode<>0
   begin
     select @stName=isnull(stname,'') from Stations where StId=@stCode
   end
   set @selected=ISNULL(@selected,1)
   
   set @outPut=''
   if (@selected=1) 
   begin
     set @outPut=''
   end
   if (@selected=2) 
   begin
     if @stCodeStr<>'0'
	 begin
       set @outPut='ایستگاه'+'['+@stCodeStr+']'
     end
   end
   else
   if (@selected=3) 
   begin
     if @stName<>''
	 begin
       set @outPut='ایستگاه'+'['+@stName+']'
     end
   end
   else
   if (@selected=4) 
   begin
     if (@stName<>'')or(@stCodeStr<>'0')
	   set @outPut='ایستگاه'
     if @stName<>''
	 begin
       set @outPut=@outPut+' '+@stName
     end
     if  @stCodeStr<>'0'
	 begin
       set @outPut=+@outPut+'['+@stCodeStr+']'
     end
   end
   else
   if (@selected=5) 
   begin
     set @outPut=''
	 set @addrlen=len(@address)
	 set @addrlen=floor(@addrlen/2)
     if (@address<>'')and(@addrlen<>0)
	   set @outPut=SUBSTRING(@address,1,@addrlen)
   end
   else
   if (@selected=6) 
   begin
     set @outPut=@address
   end
   else
   if (@selected=7) 
   begin
     if @stCodeStr<>'0'
	 begin
       set @outPut='ایستگاه'+'['+@stCodeStr+']'+' '
     end
     set @outPut=@outPut+@address
   end
   else
   if (@selected=8) 
   begin
     if @stName<>''
	 begin
       set @outPut=@outPut+' '+'ایستگاه'+'['+@stName+']'
     end
     set @outPut=@outPut+@NewLineChar+@address
   end
   else
   if (@selected=9) 
   begin
     if (@stName<>'')or(@stCodeStr<>'0')
	   set @outPut=@outPut+'ایستگاه'
     if @stName<>''
	 begin
       set @outPut=@outPut+' '+@stName
     end
     if  @stCodeStr<>'0'
	 begin
       set @outPut=+@outPut+'['+@stCodeStr+']'
     end
     set @outPut=@outPut+@NewLineChar+@address
   end
   if (@stationType>1) and(@serviceType in(1,3)) 
   begin
	  declare @sumAccept int=0
	  declare @sumNotAccept int=0
	  declare @notAcceptPercentPunish int = 0
	  declare @notAcceptPastDays int = 0
	  select @notAcceptPercentPunish = notAcceptPercentPunish,@notAcceptPastDays = notAcceptPastDays from  Savabet
			
	  select @sumAccept=sum(isnull(acceptShort,0)+isnull(acceptMedium,0)+isnull(acceptLong,0) )
	  ,@sumNotAccept=sum(isnull(notAcceptShort,0)+isnull(notAcceptMedium,0)+isnull(notAcceptLong,0) )
	  from tblDriverReport where driverCode=@driverCode and [day]>=dbo.DateBeforeNext(-@notAcceptPastDays,dbo.GetServerDate())
	  
	  

	  if (@sumNotAccept>0)
	  begin
	    if (100 - cast(CAST(isnull(@sumAccept,1) AS FLOAT) / isnull(@sumNotAccept,1) * 100 AS int))>@notAcceptPercentPunish
			set @outPut=''
      end
   end
  
   return @outPut
end