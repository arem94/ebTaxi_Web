Create proc [dbo].[Node_Api_Panel_Station_Check]
@userCode int,
@stCode int
as
begin
	declare @stCount int = 0
	select @stCount = count(*) from  Stations where stId = @stCode
	declare @firstFreeStCode int
	select @firstFreeStCode = isnull(max(stId),0)+1 from  Stations
	if(@stCount>0)
	begin
		select concat('این کد ایستگاه از قبل ایجاد شده است. اولین کد ایستگاه آزاد ',@firstFreeStCode) as msg ,0 as status, @firstFreeStCode as stCode
	end
	else
	begin
		if(@stCode>0)
			set @firstFreeStCode=@stCode
		select @firstFreeStCode as stCode ,1 as status
	end
end

