Create trigger [dbo].[trg_Contacts] 
 ON [dbo].[Contacts] 
 FOR INSERT
 as
 insert into ContactsTemp
            ( ContId
 	          ,[ContDate]
            ,[ContTime]
            ,[MoshCode]
            ,[StCode]
            ,[ChCode]
            ,[Status]
            ,[UserId]
            ,[taxicode]
            ,[SendDate]
            ,[SendTime]
            ,[UserChId]
            ,[SerType]
            ,[CarType]
            ,[Dest]
            ,[priority]
            ,[Canceled]
            ,[sharh]
            ,[PrCapacity]
            ,[PrFani]
            ,[PrTamdid]
         
            ,[EditFrom]
            ,[PcName]
            ,[StReg]
            ,[St2]
            ,[St3]
            ,[SharhInSms]
 
            ,[EshCode]
            ,[MabSer]
            ,[OkTime]
            ,[EndDate]
            ,[EndTime]
            ,[KhodroCode]
            ,[hoshCode]
            ,[maghsad]
            ,[PerDiscount]
            ,[Per]
            ,[IMEIC]
            ,[FromLat]
            ,[FromLon]
            ,[Tolat]
            ,[ToLon]
            ,[PUGDate]
            ,[PUGTime]
            ,[GetTime]
            ,[Masafat]
            ,[Finished]
            ,[Finishdate]
            ,[FinishTime]
            ,[userMab]
            ,[FreeService]
            ,[WaitingAccept]
            ,[PushTaxi1]
            ,[ExpTime]
            ,[PushTaxi2]
            ,[ExpTime2]
            ,[ExpTimeAll]
            ,[PushSecond]
            ,[PushAll]
      
            ,[TrafficPlan]
            ,[Mabdef]
 	    ,ServiceCompany
            ,DriverCompany
 	   ,MaxDiscount
 	   ,stoptime
            ,maghsad2
 	   ,stcode2
 	   ,DriverScore
 	   ,ScoreReasonID
 	   ,tolat2
 	   ,tolng2
 	   ,payType
 	   ,mabcredit
 	   ,minFare
 	   ,extraFare
	   ,backToOrigin
	   ,extraPassenger
	   ,extraLoad
	   ,extraDistance
	   ,extraKm
	   ,mapDistance1
	   ,mapDistance2
	   ,qCode
	   ,cooler
	   ,oddEvenPlan
	   ,offAlarm
	   ,uuid
	   ,arrivedTime
	   ,discountCode
	   ,serviceGroupCode
     ,isForAnotherPerson
		 ,otherPersonName 
		 ,otherPersonPhoneNumber
     ,Presence
	 ,voipId
	 ,agentType
	,tripTempReqId
      ,gender
      ,cancelTypeDrv
      ,cancelTypeOp
      ,cancellerOpCode
      ,didNotPay
      ,copyTripCode
      ,assignDriverBy
	  ,driverPolicyAccept
	  ,driverStationAccept
	  ,accessibilityStr
	  ,calcDistance	
	  ,callDate
	  ,callTime
	  ,cityCode
	  ,totalDistance
	  ,totalDuration
	  ,calcPrice
    ,tempTripCode
	,custCode
    ,mobile
 	    )
 
           select 
             ContId
 	       ,[ContDate]
            ,[ContTime]
            ,[MoshCode]
            ,[StCode]
            ,[ChCode]
            ,[Status]
            ,[UserId]
            ,[taxicode]
            ,[SendDate]
            ,[SendTime]
            ,[UserChId]
            ,[SerType]
            ,[CarType]
            ,[Dest]
            ,[priority]
            ,[Canceled]
            ,[sharh]
            ,[PrCapacity]
            ,[PrFani]
            ,[PrTamdid]
          
            ,[EditFrom]
            ,[PcName]
            ,[StReg]
            ,[St2]
            ,[St3]
            ,[SharhInSms]
      
            ,[EshCode]
            ,[MabSer]
            ,[OkTime]
            ,[EndDate]
            ,[EndTime]
            ,[KhodroCode]
            ,[hoshCode]
            ,[maghsad]
            ,[PerDiscount]
            ,[Per]
            ,[IMEIC]
            ,[FromLat]
            ,[FromLon]
            ,[Tolat]
            ,[ToLon]
            ,[PUGDate]
            ,[PUGTime]
            ,[GetTime]
            ,[Masafat]
            ,[Finished]
            ,[Finishdate]
            ,[FinishTime]
            ,[userMab]
            ,[FreeService]
            ,[WaitingAccept]
            ,[PushTaxi1]
            ,[ExpTime]
            ,[PushTaxi2]
           ,[ExpTime2]
            ,[ExpTimeAll]
            ,[PushSecond]
            ,[PushAll]

            ,[TrafficPlan]
            ,[Mabdef]
 	    ,ServiceCompany
            ,DriverCompany
 	    ,MaxDiscount
 	    ,stopTime
            ,maghsad2
 	    ,stcode2
 	    ,DriverScore
 	   ,ScoreReasonID
 	   ,tolat2
 	   ,tolng2
 	  ,payType
 	   ,mabcredit
	   ,minFare
 	   ,extraFare
           ,backToOrigin
	   ,extraPassenger
	   ,extraLoad
	   ,extraDistance
	   ,extraKm
	   ,mapDistance1
	   ,mapDistance2
       ,qCode
	   ,cooler
	   ,oddEvenPlan
	   ,offAlarm
	   ,uuid
	   ,arrivedTime
	   ,discountCode
	   ,serviceGroupCode
     ,isForAnotherPerson
		 ,otherPersonName 
		 ,otherPersonPhoneNumber
     ,Presence
	 ,voipId
	 ,agentType
   ,tripTempReqId
   ,gender

      ,cancelTypeDrv
      ,cancelTypeOp
      ,cancellerOpCode
      ,didNotPay
      ,copyTripCode
      ,assignDriverBy
	    ,driverPolicyAccept
	  ,driverStationAccept
	  ,accessibilityStr
	  ,calcDistance
	  ,callDate
	  ,callTime
	  ,cityCode
	  ,totalDistance
	  ,totalDuration
	  ,calcPrice
    ,tempTripCode
	,custCode
    ,mobile


 from inserted

 declare @contid int
 declare @uuid uniqueidentifier
 select @contid=i.contid,@uuid = i.uuid
 from inserted i	
 update  contacts set encryptId =dbo.EncryptServiceNo(@contid) where ContId=@contid

if @uuid=null
begin
   update  contacts set uuid= newId() where ContId=@contid
end

 
 declare @count int
 declare @date2 char(10)
 select  @count=count(ContId) from ContactsTemp 
 
 if( @count>10000 ) 
 begin
   set @date2=dbo.FN_MiladiToShamsi(dateadd(dd,-2,getdate()))
   delete from ContactsTemp where ContDate<=@date2 and (isnull(Finished  ,0) = 1 or status = 6)
 end
