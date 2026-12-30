Create procedure [dbo].[Node_Api_Customer_Trip_Edit_V2](
@uuid uniqueIdentifier,
@tempTripCode int)
as
BEGIN

	declare @stopTime int
	declare @backToOrigin int
	declare @moreLoad int
	declare @morePeople int
	declare @price int
	declare @extraFare numeric(18,0)



	declare @custId int
    declare @oldPrice numeric(18,0)
    declare @oldstoptime int
    declare @oldextraKm int
    declare @oldbackToOrigin tinyint
    declare @oldextraPassenger tinyint
    declare @oldextraLoad tinyint
    declare @oldextraDistance int
    declare @oldextraFare numeric(18,0)
    declare @tripCode int

	 select @oldPrice=isnull(Mabdef,0)
	 ,@oldextraFare=isnull(extraFare,0)
	 ,@oldstoptime=isnull(stopTime,0)
	 ,@oldextraKm=isnull(extraKm,0)
	 ,@oldbackToOrigin=isnull(backToOrigin,0)
	 ,@oldextraPassenger=isnull(extraPassenger,0)
	 ,@oldextraLoad=isnull(extraLoad,0)
	 ,@oldextraDistance=ISNULL(extraDistance,0)
	 ,@custId=isnull(EshCode,0)
	 ,@tripCode=contid
	 from Contacts where uuid=@uuid

	select @price=price, @stopTime= stopTime,@backToOrigin = isBackToOrigin,@moreLoad = isMoreLoad,@morePeople = isMorePeople, @extraFare=extraFare from tblTripRequestTemp where id = @tempTripCode
	update Contacts 
	set stoptime=@stopTime,Mabdef=@price,extraLoad = @moreLoad,extraPassenger = @morePeople ,backToOrigin= @backToOrigin, extraFare = @extraFare where uuid=@uuid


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
           ,@custId
           ,2
           ,@oldstoptime
           ,@oldPrice
           ,@oldbackToOrigin
           ,@oldextraLoad
           ,@oldextraPassenger
           ,@oldextraFare
           ,@oldextraKm
           ,@oldextraDistance)

end
