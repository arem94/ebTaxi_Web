Create proc [dbo].[Node_Api_Operator_CustInfo]
@telNo varchar(15)			---تلفن
AS
BEGIN

	declare @normalizedTelNo varchar(15) 
  set @telNo = dbo.RemoveFirstZero(@telNo)
  set @normalizedTelNo = dbo.Node_NormalizePhone(@telNo)

  declare @lockCount int  ----مشتری قفل اسا
  declare @lockDEsc varchar(500)=''  ----شرح قفل
  declare @moshCode int   ---- کد مشتری
  declare @moshid int      
  declare @moshtel varchar(10)  --- تلقن
  declare @moshName varchar(50)  --- تلقن
  declare @MoshAddr varchar(500)  ----آدرس
  declare @zang varchar(10)  ----آدرس
  declare @sharh varchar(50)
  declare @MoshAddres varchar(500)
  declare @MoshMob varchar(10)   --- موبایل
  declare @MoshTelCount int   --- تعداد تماس
  declare @fromMin int
  declare @ToMin  int
  declare @dateNow  char(10)
  declare @rowCnt char(8)
  declare @BackStatus int 
  declare @stCode int 
  declare @peygiriTime int 
	declare @cityName varchar(50)
	declare @cityCode int
  set @BackStatus=0

  set @moshName=''
  set @MoshAddr=''
  set @zang=''
  set @MoshAddres=''
  set @sharh=''
  set @MoshMob=''
  set @moshtel=''
  set @MoshTelCount=0

  select @peygiriTime=opTelPeygiriMinute from savabet
   
  select @lockCount=count(MLId) from MoshLock where MoshTel=@telNo and isnull(IsArc,0)=0 -------مشترک قفل می باشد

  if  ISNULL(@lockCount,0)<>0 
  begin
     select top 1 @lockDEsc=SharhLock from MoshLock where MoshTel=@telNo and isnull(IsArc,0)=0
  end

  if ISNULL(@lockCount,0)=0 
  begin
      
	select top 1 @moshCode=Eshid from Eshterakat left outer join  EshTels on(Eshcode=EshId) where ((EshTel=@telNo)or(MainMob=@telNo)) order by EshTId desc

	select top 1 @moshCode=EshCode from EshTels where  EshTel=@telNo order by EshTId desc

	select top 1 @moshid=MoshId,@moshName=moshName,@moshtel=MoshTel,@MoshMob=MoshZone,@stCode=LastSt from Moshtarek where   MoshTel=@telNo and IsArc<>2  order by MoshId desc 
   
	if (@moshid=0) and (len(@telNo)=10)
	begin
		select top 1 @moshtel=MoshTel,@moshName=moshName,@MoshMob=MoshZone,@cityCode = cityCode from Moshtarek where  Moshzone=@telNo and IsArc=0  order by MoshId desc    
	end
	
	if (@moshtel<>'')
    begin
		 select top 1 @MoshAddres= MoshAddr,@zang=MoshZang,@sharh=SharhSabet,@MoshMob=MoshZone from Moshtarek where MoshTel=@telNo 
         order by MoshId desc 
    end
	else
	begin
	   select top 1 @MoshAddres=Moshzone,@zang=MoshZang,@sharh=SharhSabet,@MoshMob=MoshZone from Moshtarek where MoshTel=@telNo   
         and len(Moshzone)>9  
       order by MoshId desc 
	end
	select @MoshTelCount= tripCount from  tblPassengerTripCount where callerId = @telNo
       --  and contdate>=dbo.DateBeforeNext(-30,dbo.FN_MiladiToShamsi(GETDATE()) )	 
end

  set @dateNow=convert(char(8),CONVERT(time,GETDATE())) 
     select top 1 @rowCnt=Conttime from moshtarek left outer join contacts on(MoshCode=MoshId) where MoshTel=@moshtel
      and ContDate=dbo.FN_MiladiToShamsi(GETDATE()) 
      order by contid desc 

   if (isnull(@rowCnt,'') )<>''
   begin           
	  set @fromMin=(cast( substring(@rowCnt,4,2) as int)+cast( substring(@rowCnt,1,2) as int)*60)
      set @ToMin=(cast( substring(@dateNow,4,2) as int)+cast( substring(@dateNow,1,2) as int)*60)
      if (abs( @ToMin-@fromMin)) <15 
		  begin   
		   set @BackStatus= -1
		  end
   end

     declare @moshid2 int
	 declare @peygiriEnable int
	 declare @conttime varchar(8)
	 set @peygiriEnable=0
	 set @moshid2=0
     select top 1 @moshid2=MoshCode,@conttime=conttime from contactsTemp left outer join Moshtarek on(moshid=moshcode) 
     where contdate=dbo.GetServerDate() 
	 and ((MoshTel=@telNo)or(MoshZone=@telNo)) 
         and ((contactsTemp.status=1) or (contactsTemp.status=0))
         and finished<>1 	
         order by contid desc

	 if isnull(@moshid2,0)<>0
	 begin
	    declare @curtime varchar(8)
		declare @difm int
		set @curtime=dbo.GetServerTime()
		set @difm=dbo.DiffMin(@conttime,@curtime)
		  if isnull(@difm,0)<@peygiriTime
		    set @peygiriEnable=1
	 end
	 
	 declare @callHeaderMessage varchar(100)
	 declare @callDetailsMessage varchar(100)

	 declare @haveCallIn30MinAgo int = 0
	 declare @before30min numeric(18,0) = dbo.Node_DateTime2Timestamp(DATEADD(Minute,-30,GETUTCDATE()))
	 select top 1 @haveCallIn30MinAgo = 1 ,@callDetailsMessage = optionStr from  tblCallResult 
	 left outer join tblCallResultOptions on opResult = optionId
	 where talkTime > 10 
	 and startTime > @before30min
	 and (caller = @telNo or caller = @normalizedTelNo)
	 order by id desc

	 if(@haveCallIn30MinAgo = 1 and @peygiriEnable = 0)
	 begin
		set @callHeaderMessage = 'تماس مجدد مسافر بدون ثبت منجر به سفر در 30 دقیقه اخیر'
	 end

	  declare @cdid int=0
	  declare @DPercent tinyint=0
	  declare @PricePer numeric(18, 0)=0
	  declare @discountDescription varchar(100) 
	  declare @UsingCount int

      select top 1 
	    @cdid=cdid,@DPercent=DPercent,@PricePer=Price

	   from CustomerDiscount where rtrim(CustMobile)=@telNo
      and isnull(UsedContId,0)=0 and StartDate+StartTime<=dbo.GetServerDate()+dbo.GetServertime()
      and EndDate+EndTime>=dbo.GetServerDate()+dbo.GetServertime()
      and DPercent<>0 
	  if (isnull(@cdid,0)<>0)
	  begin
        declare @tid int
		select top 1 @tid=ContId from Contacts where discountCode=@cdid and status in(0,1)
		if  isnull(@tid,0)=0 
		begin
	  	  set @discountDescription=cast(@DPercent as varchar(5))+' '+'تخفیف تا سقف '+' '+cast(floor(@PricePer/10) as varchar(12))+' '+'تومان' 
	    end
		else
        begin
		  set   @cdid=0
		  set @DPercent=0
		  set @PricePer=0
		end
	    
	  end


	 
	 select top 1 @cityCode = mCityId from  MapCities
	 where (startStation <= @stCode and endStation >= @stCode)

	 if(isnull(@cityCode,0)=0)
		select top 1 @cityCode = mCityId from  MapCities


     select  isnull(@lockCount,0) isBlock ,
	         isnull(@lockDEsc,'') as lockDescription,
			 isnull(@moshid,0) custCode ,
			 isnull(@moshtel,0) tel ,
			 isnull(@moshName,'') formalName,
			 isnull(@MoshAddres,'') oAddress,
			 isnull(@sharh,'') [desc]  ,  
			 '' mobile  ,
			 isnull(@MoshTelCount,0) callCount ,
			 isnull(@zang,0) zang ,
			 @peygiriEnable as isFollowUp,
			 @callHeaderMessage as callHeaderMsg,
			 @callDetailsMessage as callDetailsMsg,
			 @haveCallIn30MinAgo as haveCallIn30MinAgo,
			 @stCode as oStCode,
			 @peygiriTime as followUpTime,
			 @BackStatus as tripStatus,
			 @discountDescription as discountDescription,
			 isnull(@DPercent,0) as discountPercent,
			 isnull(@PricePer,0) as discountMaxPrice,
			 @cdid  as discountCode,
			 mCityName as cityName,
			 mCityId as cityCode,
			 centerLat,
			 centerLon as centerLng
		from MapCities where mCityId = @cityCode


END
