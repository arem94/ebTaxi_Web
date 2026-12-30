begin transaction		
	declare @tripUID BigInt
	SELECT @tripUID = NEXT VALUE FOR  dbo.UniqueNumberSequence;
	INSERT INTO [dbo].[tblTripActive]
					   (
					    [tripUID]
					   ,[startCallTime]
					   ,[endCallTime]
					   ,[saveTime]
					   ,[sendTime]
					   ,[arrivalTime]
					   ,[pugTime]
					   ,[stage]
					   ,[status]
					   ,[custCode]
					   ,[carClass]
					   ,[carDegree]
					   ,[description]
					   ,[priceFare]
					   ,[trafficalEnable]
					   ,[evenOddEnable]
					   ,[tripCompany]
					   ,[driverCompany]
					   ,[payType]
					   ,[stopTimeSec]
					   ,[voipId]
					   ,[queueCode]
					   ,[isInPersonTrip]
					   ,[agentType]
					   ,[gender]
					   ,[discountCode]
					   ,fareExtra
					   ,farePercent
					   ,fareAlternative
					   )
				SELECT 
						@tripUID
					   ,null
					   ,null
					   ,getDate()
					   ,null
					   ,null
					   ,null
					   ,1
					   ,1
					   ,@custCode
					   ,@vehicleClass
					   ,null--<carDegree, int,>
					   ,@desc
					   ,null
					   ,0--<trafficalEnable, tinyint,>
					   ,0--<evenOddEnable, tinyint,>
					   ,1 --<tripCompany, int,>
					   ,1--<driverCompany, int,>
					   ,@payType
					   ,@stopTimeSec
					   ,@voipId
					   ,null --<queueCode, int,>
					   ,0
					   ,@agentType
					   ,@gender 
					   ,@discountCode
					   
					   ,@fareExtra
					   ,@farePercent
					   ,@fareAlternative
	insert into tblTripVoices (tripUID,voipId)
	values (@tripUID,@voipId)
	insert into tblAccessibilityTrip (accessibilityCode,tripUID)
	select [value],@tripUID from STRING_SPLIT(@accessibilities,',') where isnull(@accessibilities,'')<>''
		
	insert into tblTripOpActions (opCode,actionTime,actionType,tripUID)
	values (@opCode, getDate(),1,@tripUID)
	
	;WITH custAddress AS (
		SELECT
			JSON_VALUE(value, '$.caId') as caId,
			JSON_VALUE(value, '$.rn') as rn
		FROM OPENJSON(@addresses)
	)
	insert into tblTripAddresses (tripUID,custAddressCode,orderRow)
	select @tripUID,caId,rn from custAddress
	select tripId ,tripUID from  tblTripActive where tripUID = @tripUID

commit transaction