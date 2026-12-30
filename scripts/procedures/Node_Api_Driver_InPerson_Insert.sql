Create proc [dbo].[Node_Api_Driver_InPerson_Insert]

@ostcode int,
@ostName varchar(150), --- نام ايستگاه مبدا
@dAddress varchar(200),  ---مقصد
@mobile char(11),        --- موبايل مهمان 
@custName varchar(100),   --- نام مهمان
@oAddress varchar(200),  ---آدرس مهمان
@isFreeRoute tinyint=0,  --- نوع سرويس
@driverCode int,  --- کد تاکسي
@smartCode int,
@carCode int
AS
BEGIN

	declare @Ins int
	declare @moshtarakcode int
	declare @moshtarakName varchar(100)
	declare @mehmanName varchar(100)
	declare @mehmancode int
	declare @BackRes int 
	set @BackRes=0

	set @mobile = dbo.RemoveFirstZero(@mobile)
	 
	select  top 1  @moshtarakcode =EshId,@moshtarakName =EshName from Eshterakat where MainMob=@mobile
	
	UPDATE  Moshtarek SET isarc=1 where MoshTel=@mobile and isarc=0
	
	if @moshtarakName<>'' 
		set @mehmanName=@moshtarakName
	else
		set @mehmanName=@custName
	insert into Moshtarek(MoshTel,MoshName,MoshZone,MoshAddr,MoshZang,sharhSabet,LastSt,IsArc,UserId,UserDate,cartype,NotPhInSms)
	values(@mobile,@mehmanName,@mobile,@oAddress,'','',@ostcode,0,0	,dbo.FN_MiladiToShamsi(GETDATE()) ,0,0)
	
	select @Ins=max(MoshID) from Moshtarek where Moshtel=@mobile and IsArc=0		
	
	if @moshtarakcode<>'' 
		set @mehmancode=@moshtarakcode
	else
		set @mehmancode=@Ins
	
	
	declare @isoutSide int
    select @isoutSide=isnull(outsideCity,0) from Stations where stid=@ostcode

	if isnull(@isoutSide,0)=0 
	begin
              UPDATE stregister 
              SET  stroutdate = dbo.Fn_miladitoshamsi(Getdate()), 
                   strouttime = CONVERT(CHAR(8), CONVERT(TIME, Getdate())),
					exitType = 0

              WHERE  stroutdate IS NULL 
                 AND taxicode = @driverCode 
	end	
	else
	begin
              UPDATE StRegisterOutCity 
              SET    stroutdate = dbo.Fn_miladitoshamsi(Getdate()), 
                   strouttime = CONVERT(CHAR(8), CONVERT(TIME, Getdate())) ,
				   exitType = 0
              WHERE  stroutdate IS NULL 
                 AND taxicode = @driverCode 
	end	

	insert into Contacts(
	  ContDate,
	  ContTime,
	  sendDate,
	  SendTime,
	  MoshCode,
	  StCode,
	  [Status],
	  UserId,
	  SerType,
	  CarType,
	  [priority]
	  ,Canceled,
	  sharh,
	  PcName,
	  StReg,
	  SharhInSms,
	  EshCode,		  
	  Maghsad,			  
	  Dest,
	  taxiCode,
	  hoshCode,
	  KhodroCode,
	  Presence)
	values(
	   dbo.FN_MiladiToShamsi(GETDATE()) 
	  ,convert(char(8),CONVERT(time,GETDATE())) 
	  ,dbo.FN_MiladiToShamsi(GETDATE()) 
	  ,convert(char(8),CONVERT(time,GETDATE())) 
	  ,@Ins
	  ,@ostcode
	  ,1
	  ,0
	  ,@isFreeRoute
	  ,0
	  ,0
	  ,0
	  ,''
	  ,'InPerson'
	  ,@ostcode
	  ,0
	  ,@mehmancode	  
	  ,@dAddress			  
	  ,''
	  ,@driverCode
	  ,@smartCode
	  ,@carCode
	  ,1) 
	DECLARE @RowCount INTEGER
	SELECT @RowCount = @@IDENTITY
	if @RowCount>0 set @BackRes=1		




	return @BackRes
END
