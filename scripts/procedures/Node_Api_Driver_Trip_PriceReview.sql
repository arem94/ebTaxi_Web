Create proc [dbo].[Node_Api_Driver_Trip_PriceReview] 
 @tripCode INT
,@stoptime int
,@extraKm int
,@backToOrigin tinyint
,@extraPassenger tinyint
,@extraLoad tinyint
,@extraDistance int
,@extraFare numeric(18,0)=-1
,@userId int=-1
,@driverCode int
,@userType tinyint=1
AS 
BEGIN 
   declare @result int
   set @result=0

   declare @changeValid int
   set @changeValid=1
   declare @extrafareTrue numeric(18,0)
   set @extrafareTrue=@extraFare

   declare @oldPrice numeric(18,0)

   declare @oldstoptime int
   declare @oldextraKm int
   declare @oldbackToOrigin tinyint
   declare @oldextraPassenger tinyint
   declare @oldextraLoad tinyint
   declare @oldextraDistance int
   declare @oldextraFare numeric(18,0)
   declare @distance1 int
   declare @distance2 int
   declare @taxicode int
   declare @stCode int


	 select @distance1=isnull(mapDistance1,0)
	 ,@distance2=isnull(mapDistance2,0)
	 ,@oldPrice=isnull(Mabdef,0)
	 ,@oldextraFare=isnull(extraFare,0)
	 ,@oldstoptime=isnull(stopTime,0)
	 ,@oldextraKm=isnull(extraKm,0)
	 ,@oldbackToOrigin=isnull(backToOrigin,0)
	 ,@oldextraPassenger=isnull(extraPassenger,0)
	 ,@oldextraLoad=isnull(extraLoad,0)
	 ,@oldextraDistance=ISNULL(extraDistance,0)
	 ,@taxicode=isnull(taxicode,0)
	 ,@stCode=ISNULL(StCode,0)
	 from Contacts where ContId=@tripCode and taxicode = @driverCode


    
	if @extrafareTrue=-1 
	begin
	  set @extrafareTrue=@oldextraFare
	end


 declare @price float = dbo.CalcPriceByStationCode(
									isnull(@stoptime,0),
									0,
									isnull(@backToOrigin,0),
									isnull(@distance1,0) ,
									isnull(@distance2,0) ,
									isnull(@extraKm,0)  ,
                                    isnull(@extraPassenger,0),
                                    isnull(@extraLoad,0),
                                    isnull(@extraDistance,0), 
									isnull(@extrafareTrue,0),           
									0,           
									0,  
									@stCode,         
									0,
									0)

    if  (@userType=1) and (@price*10<@oldPrice)
	begin   
	  declare @reviewPriceLessAllow int
	  select  @reviewPriceLessAllow=isnull(reviewPriceLessAllow,0) from Savabet
	  if @reviewPriceLessAllow=0 
	  begin
	    set @changeValid=0
		set @result=@oldPrice
         insert into AndroidMes(CarCode,Mobile,SendRecType,Message,SaveDate,SaveTime,IMEI,taxicode)
          values(@taxicode
          ,''
          ,3
          ,'1^'+'مجاز به بازبینی قیمت با قیمت کمتر نمی باشید'
          ,dbo.getserverdate()
          ,dbo.GetServerTime()
          ,''
          ,cast(@taxicode as varchar(11))
          )

      end
    end
	if (@changeValid=1) 
	begin
     update Contacts  set stoptime=@stoptime
     ,extraKm=@extraKm
     ,extraDistance =@extraDistance
     ,backToOrigin=@backToOrigin
     ,extraPassenger=@extraPassenger
	 ,extraLoad=@extraLoad
	 ,extrafare=@extrafareTrue
	 where contid=@tripCode
	  and taxicode = @driverCode

	
     update Contacts set Mabdef=@price*10 where ContId=@tripCode  and taxicode = @driverCode
	 set @result=@price*10

    INSERT INTO [dbo].[ContactsPriceLog]
           ([tripCode]
           ,[saveDate]
           ,[saveTime]
           ,[userId]
           ,[userType]
           ,[stoptime]
           ,[servicePrice]
           ,[backToOrigin]
           ,[extraLoad]
           ,[extraPassenger]
           ,[extraFare]
           ,[extraKm]
           ,[extraDistance])
     VALUES
           (@tripCode
           ,dbo.GetServerDate()
           ,dbo.GetServerTime()
           ,@userId
           ,@userType
           ,@oldstoptime
           ,@oldPrice
           ,@oldbackToOrigin
           ,@oldextraLoad
           ,@oldextraPassenger
           ,@oldextraFare
           ,@oldextraKm
           ,@oldextraDistance)

     end


	 select @result as result, 1 as  [status] , 'مبلغ سفر شما با موفقیت بازنگری شد' as msg
END



