Create proc [dbo].[Node_Api_Operator_Trip_Insert_Failed]
(@opCode int,@params varchar(max))
as
BEGIN
	insert into [ebLogs].[dbo].[tblTripInsertFailedLogs] (tripParams,saveTime,opCode)values (@params,getDate(),@opCode)
	
	insert into tblSms (receiver,msgText)
	SELECT '09156193802',
	concat(
			'فرم از دست رفته : ',
			JSON_VALUE(@params, '$.mobile')
			,' از : ',
			(
				SELECT TOP 1 JSON_VALUE([value], '$.fullAddress')
				FROM OPENJSON(JSON_QUERY(@params, '$.addresses'))
			)
			,' به : ',
			(
				SELECT TOP 1 JSON_VALUE([value], '$.fullAddress')
				FROM OPENJSON(JSON_QUERY(@params, '$.addresses')) order by [key] desc
			)
		)
	

end