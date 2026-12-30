Create proc [dbo].[Node_Api_Panel_Lines_Check]
@userCode int,
@lineCode int
as
begin
	declare @lineCount int = 0
	select @lineCount = count(*) from  Khat where KhCode = @lineCode
	
	declare @firstFreeLineCode int
	select @firstFreeLineCode = max(khCode)+1 from  khat

	if(@lineCount>0)
	begin
		select concat('این شماره خط از قبل ایجاد شده است. اولین کد خط آزاد ',@firstFreeLineCode) as msg ,0 as status, @firstFreeLineCode as lineCode
	end
	else
	begin
		if(isnull(@lineCode,0)=0)
		begin
			select @firstFreeLineCode as lineCode ,1 as status
		end
		else
		begin
			select @lineCode as lineCode ,1 as status
		end	
	end
end

