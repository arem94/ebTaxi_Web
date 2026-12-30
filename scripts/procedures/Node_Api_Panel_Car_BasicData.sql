 Create proc [dbo].[Node_Api_Panel_Car_BasicData]
 @companyCode int,
 @userCode int
as
begin
	select 
	khCode as lineCode,
	khName as lineName
	from Khat
	
	select 
	queueCode,
	queueName
	from queue
		
	select 
	tCode,
	tName 
	from CarType
			
	select 
	className,
	classId 
	from CarClass
end



