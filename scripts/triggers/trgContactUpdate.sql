Create TRIGGER [dbo].[trgContactUpdate] ON [dbo].[Contacts] 
FOR UPDATE
AS
	declare @status int;
	declare @contid int;
	declare @StCode int
	declare @taxicode int
	declare @SendDate char(10)
	declare @SendTime char(8)
	declare @UserChId smallint
    declare @RepLyStatus tinyint
	declare @per tinyint
	declare @MabDef numeric(18, 0)
    declare @Finished  tinyint
	declare @Finishdate char(10)
	declare @FinishTime char(8)	
	declare @PerDiscount	tinyint	
	declare @KhodroCode	int	
	declare @HoshCode	int	
	declare @PUGDate	char(10)	
	declare @PUGTime	char(8)	
	declare @callDate	char(10)	
	declare @callTime	char(8)	

	declare @FreeService	tinyint	
	declare @WaitingAccept	tinyint	
	declare @PushTaxi1	int	
	declare @ExpTime	char(8)	
	declare @PushTaxi2	int	
	declare @ExpTime2	char(8)	
	declare @ExpTimeAll	char(8)	
	declare @PushSecond	tinyint	
	declare @PushAll	tinyint	
	declare @ServiceCompany	int	
	declare @DriverCompany	int	
	declare @MaxDiscount numeric(18,0)
	declare @stoptime int
	declare @StCode2 int
	declare @maghsad varchar(150)
	declare @maghsad2 varchar(150)
	declare @DriverScore int
	declare @ScoreReasonID int
	declare @paytype tinyint
	declare @mabcredit numeric(18,0)
    declare @PUGLat	float	
    declare @PUGLon	float	
    declare @FinishLat	float	
    declare @FinishLon	float	
    declare @CancellVoipStatus	tinyInt	
	declare @cancelType int
	declare @cancelTypeDrv int

	declare @backToOrigin tinyint

	declare @extraKm int
	declare @extraPassenger tinyint
	declare @extraLoad tinyint
	declare @extraDistance int
	declare @mapDistance1 int
	declare @mapDistance2 int
	declare @changeAddrOp int
	declare @changeStOp int
	declare @otherPersonName varchar(50)
	declare @sharh varchar(40)

	declare @otherPersonPhoneNumber varchar(11)
	declare @isForAnotherPerson tinyint

	declare @cooler tinyint
	declare @oddEvenPlan tinyint
	declare @offAlarm tinyint
	declare @uuid uniqueidentifier
	declare @encryptId char(6)
	declare @dest varchar(200)

	declare @arrivedTime datetime2(7)
	declare @discountCode int
	declare @serviceGroupCode int
	declare  @gender SmallInt
	declare @calcDistance int
	declare @driverPolicyAccept int
	declare  @driverStationAccept int
	declare @mabSer int
	declare @totalDistance int
	declare @totalDuration int
	declare @calcPrice int
	declare @custCode int 
	declare @accessibilityStr varchar(500)
	declare @publishTime datetime2(7)


    select @status=i.Status
	,@contid=i.contid
	,@StCode=i.StCode
	,@taxicode=i.taxicode
	,@SendDate=i.SendDate
	,@SendTime=i.SendTime
	,@UserChId=i.UserChId
	,@per=i.per
	,@sharh=i.sharh
	,@MabDef=i.MabDef
	,@Finished=i.Finished
	,@Finishdate=i.Finishdate
	,@FinishTime=i.FinishTime
	,@PerDiscount=i.PerDiscount
	,@KhodroCode=i.KhodroCode
	,@HoshCode=i.HoshCode
	,@PUGDate=i.PUGDate	
	,@PUGTime=i.PUGTime
	,@FreeService=i.FreeService
	,@WaitingAccept=i.WaitingAccept	
	,@PushTaxi1=i.PushTaxi1	
	,@ExpTime=i.ExpTime	
	,@PushTaxi2=i.PushTaxi2	
	,@ExpTime2=i.ExpTime2	
	,@ExpTimeAll=i.ExpTimeAll	
	,@PushSecond=i.PushSecond
	,@PushAll=i.PushAll	
	,@ServiceCompany=i.ServiceCompany	
	,@DriverCompany=i.DriverCompany	
	,@MaxDiscount=i.MaxDiscount
	,@stoptime=i.stopTime
	,@stcode2=stcode2
	,@maghsad2=maghsad2
	,@maghsad=maghsad

	,@DriverScore=DriverScore
	,@ScoreReasonID=ScoreReasonID
	,@paytype=paytype
	,@mabcredit=mabcredit
	,@PUGLat=PUGLat	
    ,@PUGLon=PUGLon	
    ,@FinishLat=FinishLat	
    ,@FinishLon=FinishLon	
    ,@CancellVoipStatus=CancellVoipStatus	
    ,@cancelType=cancelType	
	,@cancelTypeDrv=cancelTypeDrv	

	,@backToOrigin=backToOrigin

	,@extraKm=extraKm
	,@extraPassenger=extraPassenger
	,@extraLoad=extraLoad
	,@extraDistance=extraDistance
	,@mapDistance1=mapDistance1
	,@mapDistance2=mapDistance2
	,@changeAddrOp=changeAddrOp
	,@changeStOp=changeStOp
	,@otherPersonName=otherPersonName
	,@otherPersonPhoneNumber=otherPersonPhoneNumber
	,@isForAnotherPerson=isForAnotherPerson
	,@cooler=cooler
	,@oddEvenPlan=oddEvenPlan
	,@offAlarm=offAlarm

	,@uuid= uuid
	,@encryptId = encryptId
	,@arrivedTime=arrivedTime
	,@discountCode =discountCode
	,@serviceGroupCode=serviceGroupCode
   ,@gender=gender
   ,@dest = dest
   , @driverPolicyAccept =driverPolicyAccept
    , @driverStationAccept=driverStationAccept
	,@calcDistance = calcDistance
	,@callDate = callDate
	,@callTime = callTime
	,@mabSer= mabSer
	,@totalDistance = totalDistance
	,@totalDuration = totalDuration
	,@calcPrice = calcPrice
	,@custCode = custCode
	,@accessibilityStr=accessibilityStr
	,@publishTime = publishTime
	
	from inserted i;	
	
--	if update(Status)
	 update ContactsTemp set
	 Status=@status 
	,StCode=@StCode
	,taxicode=@taxicode
	,SendDate=@SendDate
	,SendTime=@SendTime
	,UserChId=@UserChId
	,per=@per
	,MabDef=@MabDef
	,Finished=@Finished
	,sharh=@sharh
	,Finishdate=@Finishdate
	,FinishTime=@FinishTime
	,PerDiscount=@PerDiscount
	,KhodroCode=@KhodroCode
	,HoshCode=@HoshCode
	,PUGDate=@PUGDate	
	,PUGTime=@PUGTime
	,FreeService=@FreeService
	,WaitingAccept=@WaitingAccept	
	,PushTaxi1=@PushTaxi1	
	,ExpTime=@ExpTime	
	,PushTaxi2=@PushTaxi2	
	,ExpTime2=@ExpTime2	
	,ExpTimeAll=@ExpTimeAll	
	,PushSecond=@PushSecond
	,PushAll=@PushAll	
	,ServiceCompany=@ServiceCompany	
	,DriverCompany=@DriverCompany	
	,MaxDiscount=@MaxDiscount
	,stopTime=@stoptime
	,stcode2=@StCode2
	,maghsad=@maghsad
	,maghsad2=@maghsad2
	,DriverScore=@DriverScore
	,ScoreReasonID=@ScoreReasonID
	,paytype=@paytype
	,mabcredit=@mabcredit
	,PUGLat=@PUGLat	
    ,PUGLon=@PUGLon	
    ,FinishLat=@FinishLat	
    ,FinishLon=@FinishLon	
    ,CancellVoipStatus=@CancellVoipStatus	
	,cancelType=@cancelType
	,cancelTypeDrv=@cancelTypeDrv
	,backToOrigin=backToOrigin
	,extraKm=@extraKm
	,extraPassenger=@extraPassenger
	,extraLoad=@extraLoad
	,extraDistance=@extraDistance
	,mapDistance1=@mapDistance1
	,mapDistance2=@mapDistance2
	,changeAddrOp=@changeAddrOp
	,changeStOp=@changeStOp
	,otherPersonName=@otherPersonName
	,otherPersonPhoneNumber=@otherPersonPhoneNumber
	,cooler=@cooler
	,oddEvenPlan=@oddEvenPlan
	,offAlarm=@offAlarm
	,uuid= @uuid
	,arrivedTime=@arrivedTime
	,discountCode =@discountCode
	,serviceGroupCode= @serviceGroupCode
	,encryptId = @encryptId
	,gender=@gender
	,dest = @dest
	,driverPolicyAccept =@driverPolicyAccept
    ,driverStationAccept=@driverStationAccept
	,calcDistance=@calcDistance
	,callDate = @callDate
	,callTime = @callTime
	,mabSer=@mabSer
	,totalDistance = @totalDistance
	,totalDuration = @totalDuration
	,calcPrice = @calcPrice
	,custCode = @custCode
	,accessibilityStr=@accessibilityStr
	,publishTime = @publishTime
	 where contid=@contid
