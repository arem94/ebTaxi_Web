
create FUNCTION [dbo].[checkIsValidTraffical] (@khodroCode int,@serviceCode int) 
RETURNS int
AS  
BEGIN 
  DECLARE @res  as Integer
  set @res=-1
  declare @oddEvenCheck int
  declare @trafficalCheck int
  declare @sourceSt int=0
  declare @destst1 int=0
  declare @destst2 int=0
  declare @p3 varchar(3)=''
  declare @trafficalValid int=0
  declare @oddEvenValid int=0
  declare @curTime varchar(8)
  declare @plakstatus  int= 0  --    0 invalid  1 odd   2 even
  declare @ragham3 int  
  declare @dayoffWeekLatin int  
  declare @addevenOk int=0
  declare @validst int =0


  set @curTime =dbo.GetServerTime()

  select @oddEvenCheck=isnull(oddEvenCheck,0),@trafficalCheck=isnull(trafficalCheck,0) from Savabet
  if (@oddEvenCheck=0 and @trafficalCheck=0 )
    set @res=1

  if (@res=-1) and(@oddEvenCheck=1) -- check khodro
  begin
	select @trafficalValid=isnull(trafficalValid,0),@oddEvenValid=isnull(oddEvenValid,0),@p3=rtrim(rtrim(isnull(p3,'')))  from Khodro where id=@khodroCode
    if (@trafficalValid=1 and @oddEvenValid=1 )
      set @res=1
    if len(@p3)<>3
	  set @plakstatus=0
    else
	begin
	  set @ragham3=cast( substring(@p3,3,1) as int)
	  if @ragham3%2= 0 
	    set @plakstatus=2
      else
	    set @plakstatus=1

		SELECT @dayoffWeekLatin=DATEPART(dw,GETDATE())
   
	  if (@plakstatus=1)and(@dayoffWeekLatin in(1,3,5,6)) 
	    set @addevenOk=1
	  if (@plakstatus=2)and(@dayoffWeekLatin in(2,4,6,7)) 
	    set @addevenOk=1
    end
  end

  if (@res=-1) 
  begin
	
	select @sourceSt=isnull(stcode,0),@destst1=isnull(St3,0),@destst2=isnull(stcode2,0)    from Contacts where ContId=@serviceCode

	declare @Traffical int
	declare @oddEven int
	declare @trafficalStartTime varchar(8)
	declare @trafficalEndTime varchar(8)
	declare @oddEvenStartTime varchar(8)
	declare @oddEvenEndTime varchar(8)

	if (@sourceSt<>0)
	begin
	  set @validst=0
	  set @Traffical=0
	  set @oddEven=0
	  select @oddEven=isnull(oddEven,0),@Traffical=isnull(Traffical,0)
	  ,@trafficalStartTime=isnull(trafficalStartTime,'00:00:00')
	  ,@trafficalEndTime=isnull(trafficalEndTime,'00:00:00')
	  ,@oddEvenStartTime=isnull(oddEvenStartTime,'00:00:00')
	  ,@oddEvenEndTime=isnull(oddEvenEndTime,'00:00:00')
	   from Stations where stid=@sourceSt

	  if ((isnull(@oddEven,0)=0)and(isnull(@Traffical,0)=0))
        set @validst=1

	  if ((isnull(@oddEven,0)=1)and(isnull(@oddEvenValid,0)=1) and (isnull(@Traffical,0)=0)) 
        set @validst=1	  
	  if ((isnull(@Traffical,0)=1)and(isnull(@TrafficalValid,0)=1) and (isnull(@oddEven,0)=0)) 
        set @validst=1	  
	  
--	  if ((isnull(@Traffical,0)=1)and(isnull(@TrafficalValid,0)=1))
--	    set @validst=1

      if ((@res=-1)and(isnull(@Traffical,0)=1)) and (@validst=0)
	  begin
	    if  ((@curTime>=@trafficalStartTime)and(@curTime<=@trafficalEndTime))
		  set  @res=0
	  end
     if ((@res=-1)and(isnull(@oddEven,0)=1) and(@plakstatus<>0)) and (@validst=0)
	  begin
	    if  ((@curTime>=@oddEvenStartTime)and(@curTime<=@oddEvenEndTime)and(@addevenOk=0))
		  set  @res=0
	  end
	end
	
	if (@destst1<>0)
	begin
	  set @validst=0
	  set @Traffical=0
	  set @oddEven=0
	  select @oddEven=isnull(oddEven,0),@Traffical=isnull(Traffical,0)
	  ,@trafficalStartTime=isnull(trafficalStartTime,'00:00:00')
	  ,@trafficalEndTime=isnull(trafficalEndTime,'00:00:00')
	  ,@oddEvenStartTime=isnull(oddEvenStartTime,'00:00:00')
	  ,@oddEvenEndTime=isnull(oddEvenEndTime,'00:00:00')
	   from Stations where stid=@destst1

	  if ((isnull(@oddEven,0)=0)and(isnull(@Traffical,0)=0))
        set @validst=1

	  if ((isnull(@oddEven,0)=1)and(isnull(@oddEvenValid,0)=1) and (isnull(@Traffical,0)=0)) 
        set @validst=1	  
	  if ((isnull(@Traffical,0)=1)and(isnull(@TrafficalValid,0)=1) and (isnull(@oddEven,0)=0)) 
        set @validst=1	  

      if ((@res=-1)and(isnull(@Traffical,0)=1)) and (@validst=0)
	  begin
	    if  ((@curTime>=@trafficalStartTime)and(@curTime<=@trafficalEndTime))
		  set  @res=0
	  end
     if ((@res=-1)and(isnull(@oddEven,0)=1) and(@plakstatus<>0)) and (@validst=0)
	  begin
	    if  ((@curTime>=@oddEvenStartTime)and(@curTime<=@oddEvenEndTime)and(@addevenOk=0))
		  set  @res=0
	  end
	end

	if (@destst2<>0)
	begin
	  set @validst=0
	  set @Traffical=0
	  set @oddEven=0
	  select @oddEven=isnull(oddEven,0),@Traffical=isnull(Traffical,0)
	  ,@trafficalStartTime=isnull(trafficalStartTime,'00:00:00')
	  ,@trafficalEndTime=isnull(trafficalEndTime,'00:00:00')
	  ,@oddEvenStartTime=isnull(oddEvenStartTime,'00:00:00')
	  ,@oddEvenEndTime=isnull(oddEvenEndTime,'00:00:00')
	   from Stations where stid=@destst2

	  if ((isnull(@oddEven,0)=0)and(isnull(@Traffical,0)=0))
        set @validst=1

	  if ((isnull(@oddEven,0)=1)and(isnull(@oddEvenValid,0)=1) and (isnull(@Traffical,0)=0)) 
        set @validst=1	  
	  if ((isnull(@Traffical,0)=1)and(isnull(@TrafficalValid,0)=1) and (isnull(@oddEven,0)=0)) 
        set @validst=1	  

      if ((@res=-1)and(isnull(@Traffical,0)=1)) and (@validst=0)
	  begin
	    if  ((@curTime>=@trafficalStartTime)and(@curTime<=@trafficalEndTime))
		  set  @res=0
	  end
     if ((@res=-1)and(isnull(@oddEven,0)=1) and(@plakstatus<>0)) and (@validst=0)
	  begin
	    if  ((@curTime>=@oddEvenStartTime)and(@curTime<=@oddEvenEndTime)and(@addevenOk=0))
		  set  @res=0
	  end
	end

  end


  if (@res=-1)
    set @res=1

  --set @res=@validst
  return @res
END

