Create proc [dbo].[Node_Api_Panel_Users]
@offset int = 0,
@firstName varchar(50),
@lastName varchar(50),
@mobile varchar(11),
@companyCode int,
@natCode varchar(11),
@userCode int,
@showOnlyActive bit

as
begin
	WITH UserHierarchy AS (
	    -- شروع از کاربر امیر
	    SELECT user01,parentUser
	    FROM ManageTaxi.dbo.Users
	    WHERE user01 = @userCode
	    
	    UNION ALL
	    
	    -- جستجوی بازگشتی برای پیدا کردن زیرمجموعه‌ها
	    SELECT u.user01,u.parentUser
	    FROM  ManageTaxi.dbo.Users u
	    INNER JOIN UserHierarchy uh ON u.ParentUser = uh.user01 and u.user01 <> u.parentUser
	)


	select
	user01 as uid,
	username,
	dbo.Node_Decrypt([password]) as [password],
		dbo.Node_Decrypt([password]) as [passwordCheck],

	isNull(twoStepVerify,0)  as twoStepVerify,
	user04 as firstName,
	'' as lastName,
	user05 as mobile,
	address,
	isNull(isArchive,0)  as isArchive,
	startActivity,
	endActivity,

	shebaNumber as sheba,

	lastLoggin,
	relation,
	natCode,
	companyCode,
	lineCode,
	ipFilter,
	userSip,
	passSip,
	defStCode,
	enableManageCompanyAccess,
	isnull(enablePanel,0) as enablePanel ,
	(select STRING_AGG(groupName,' , ') from tblUserGroup 
	left outer join tblGroups on gid = groupCode
	where userCode = user01) as accessLevelStr

	from  ManageTaxi.dbo.Users
	where
	(user04 LIKE '%'+@firstName+'%'   or isnull(@firstName,'')='') 
	and
	(natCode LIKE '%'+@natCode+'%' or isnull(@natCode,'')='') 
	and
	(user05 LIKE '%'+@mobile+'%' or isnull(@mobile,'')='') 
	and ((user01 in (select user01 from UserHierarchy)) or dbo.Node_IsMemberOfCompany(user01,@companyCode)=1)
	and (@userCode = 1 or (@userCode<>1 and user01 <> 1))
	and ((isnull(isArchive,0) = 0 and @showOnlyActive = 1) or @showOnlyActive = 0)
	order by uid desc OFFSET isnull(@Offset,0) ROWS FETCH NEXT 20 ROWS ONLY

end