  SELECT TOP (1000) 
   [id] as feedbackCode
  ,concat('مهمان : ',t3.custName) as title
  ,concat('کد سفر : ',t1.tripCode)  as [description] 
  ,[saveTime]
FROM [EbTaxi].[dbo].[tblTripFeedback] as t1
left outer join Contacts t2 on contid = tripCode
left outer join tblCustomer t3 on  t2.custCode = t3.custId
where exists (select 1 from tblTripFeedbackActor where feedbackCode = t1.[id] and opCode = @opCode and actionTime is null)
and finishedTime is null
