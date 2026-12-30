
declare @last24hour datetime2(7) = dateadd(hour,-24,getDate())
declare @after5minute datetime2(7) = dateadd(minute,5,getDate())

SELECT TOP (1000) 
   [id] as feedbackCode
  ,concat('مهمان : ',t3.custName) as title
  ,concat('کد سفر : ',t1.tripCode)  as [description] 
  ,[saveTime]
  ,startTime
FROM [EbTaxi].[dbo].[tblTripFeedback] as t1
left outer join Contacts t2 on contid = tripCode
left outer join tblCustomer t3 on  t2.custCode = t3.custId
where
  startTime > @last24hour
  and startTime < @after5minute
  and not exists (
        select 1 from tblTripFeedbackActor where feedbackCode = t1.[id] and actionTime is null
  )
  and exists (
        SELECT 1
        FROM OPENJSON(t1.RatingItems) AS S
        INNER JOIN dbo.RatingItems AS R
            ON TRY_CAST(S.[value] AS INT) = R.rid
        WHERE ISNULL(R.followUpRequire, 0) = 1
  )