Create proc [dbo].[Node_Api_Core_ImamReza]
(@driverCode int)
as
BEGIN
	declare @today char(10) = dbo.Node_2ShamsiDate(getDate())
	declare @count int = 0
	select @count = count(*) from  tblActiveDriver where driverCode = @driverCode and enterTime > dbo.Node_2DateTime(@today,'08:01:00')

	-- if(@count=0 and getDate()>dbo.Node_2DateTime(@today,'08:01:00'))
	-- begin
	-- 	insert into tblPush (receiver,msgText,sendTime,ttl,chanel)
	-- 	select @driverCode,
	-- 	(select 8 as type ,JSON_QUERY((select dbo.Node_2DateTime(@today,'20:00:00') as time
	-- 	,'https://dl.musicsweb.ir/musics/02/02/UNKNOWN%20-%20SALAVATE%20KHASE%20-%20320%20-%20musicsweb.ir.mp3' as audioUrl
	-- 	,'https://mashhad133s.efspco.ir/files/imamreza.jpg'as imageUrl for json path ,without_array_wrapper)) as message for json path ,without_array_wrapper) as msgText,
	-- 	getDate(),50,'driver' 
	-- end

	-- set @count = 0
	-- select @count = count(*) from  tblActiveDriver where driverCode = @driverCode and enterTime > dbo.Node_2DateTime(@today,'20:01:00')

	-- if(@count=0 and getDate()>dbo.Node_2DateTime(@today,'20:01:00'))
	-- begin
	-- 	insert into tblPush (receiver,msgText,sendTime,ttl,chanel)
	-- 	select @driverCode,
	-- 	(select 8 as type ,JSON_QUERY((select dbo.Node_2DateTime(dbo.Node_2ShamsiDate(dateadd(day,1,getDate())),'08:00:00') as time
	-- 	,'https://dl.musicsweb.ir/musics/02/02/UNKNOWN%20-%20SALAVATE%20KHASE%20-%20320%20-%20musicsweb.ir.mp3' as audioUrl
	-- 	,'https://mashhad133s.efspco.ir/files/imamreza.jpg'as imageUrl for json path ,without_array_wrapper)) as message for json path ,without_array_wrapper) as msgText,
	-- 	getDate(),50,'driver' 
	-- end

end     

