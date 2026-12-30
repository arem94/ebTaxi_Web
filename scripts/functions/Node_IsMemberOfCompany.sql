
Create function [dbo].[Node_IsMemberOfCompany] (@userCode int  ,@companyCode int)
returns tinyint
as
begin
	declare @count int = 0
	declare @access bit
	select @access = isnull(enableManageCompanyAccess,0)  from ManageTaxi.dbo.Users where user01 = @userCode
	
	select @count = count(*) from ManageTaxi.dbo.Users as t1
	--left outer join tblUsers as t2 on t1.uId = t2.parentUser
	where t1.user01 = @userCode
	and ( @companyCode= t1.companyCode or isnull(@companyCode,0) = 0)
	
	if(@count>1 OR @access = 1)
	begin
		set @count = 1
	end
	return @count
end


