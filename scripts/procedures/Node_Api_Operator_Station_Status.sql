Create proc [dbo].[Node_Api_Operator_Station_Status]
@stCode int=0 
AS
BEGIN

      declare @sercounts int
	  declare @ycounts int
	  declare @wcounts int
      declare @isred int

	  declare @bachstatus int
	  declare @bachstatusDesc varchar(50)

	  set @bachstatus=0
	  set @bachstatusDesc='سرویس دهی در اسرع وقت'

      select @ycounts=yellow,@wcounts=White from stations 
       where  StId=@stCode

      select @sercounts=count(Status) from Contacts left outer join stations on(stid=stcode)
       where Status=0 and Stcode=@stCode

 
       if isnull(@wcounts,0)<isnull(@sercounts,0)
	     set @bachstatus=1
       if isnull(@ycounts,0)<isnull(@sercounts,0)
	     set @bachstatus=2

    if @bachstatus=0 
	begin

         select @isred=LSt  from LockStations where lst=@stCode
         and((LFromDate<dbo.GetServerDate())
         or((LFromDate=dbo.GetServerDate())
         and(LFromTime<dbo.GetServerTime())))
         and((LToDate>dbo.GetServerDate())
         or((LToDate=dbo.GetServerDate())
         and(LToTime>dbo.GetServerTime())))
		 
		 if isnull(@isred,0)<>0 
		   set @bachstatus=2  

	end
	if isnull(@bachstatus,0) =1
	  set @bachstatusDesc='سرویس دهی با انتظار'

	if isnull(@bachstatus,0) =2
	  set @bachstatusDesc='امکان سرویس دهی وجود ندارد'
 
 select isnull(@bachstatus,0) as [status],@bachstatusDesc as [desc]
  


END
