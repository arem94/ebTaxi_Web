WITH UserHierarchy AS (
    -- شروع از کاربر ادمین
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
	user01 as userCode,
	username,
	dbo.Node_Decrypt([password]) as [password],
	dbo.Node_Decrypt([password]) as [passwordCheck],
	isNull(twoStepVerify,0)  as twoStepVerify,
	user04 as fullName,
	user05 as mobile,
	address,
	shebaNumber as iban,
	cast(1 as bit) as isLocked,
	isnull(
		(
			select top 1 t1.lockStatusDesc 
			from  ManageTaxi.dbo.userStatus  as t1
			where userCode = user01 
			order by id desc
		),
		(
			select top 1 concat(statusStr,' - ',dbo.Node_2ShamsiDate(reqTime),' ',dbo.Node_2Time(reqTime))
			from  ManageTaxi.dbo.UserLogginLogs
			where userCode = 1 
			order by reqTime desc
		)
	) headerText,
	lastLoggin,
	isnull((select 1 from   manageTaxi.dbo.UserStatus where userCode = user01 and lockTime is null),1) AS isActive,
	relation,
	natCode,
	t1.companyCode,
	tblUserGroup.groupCode as userGroupCode,
	tblGroups.groupName as accessLevelStr,

	
	lineCode,
	ipFilter,
	userSip,
	defStCode,
	enableManageCompanyAccess,
	enableTrackingFeedback,
	isnull(enablePanel,0) as enablePanel 

from  ManageTaxi.dbo.Users t1
left outer join tblUserGroup on userCode  = user01
left outer join tblGroups on groupCode  = gId

Where 
    (isnull(@searchTerm,'')='' 
        or [dbo].[Node_NormalizePersianText](user04) LIKE '%'+[dbo].[Node_NormalizePersianText](@searchTerm)+'%'
        or natCode LIKE '%'+@searchTerm+'%'
        or user05 LIKE '%'+@searchTerm+'%'
        or userSip LIKE '%'+@searchTerm+'%'
        or concat(user01,'') = @searchTerm) 
    and ((user01 in (select user01 from UserHierarchy)) or dbo.Node_IsMemberOfCompany(user01,@companyCode)=1 )
	and (@userCode = 1 or (@userCode<>1 and user01 <> 1)) --عدم نمایش یوزر delveloper برای دیگران
	and (
		@showOnlyActive = 0 
		or 
		(@showOnlyActive = 1
			and (
				exists (select 1 from manageTaxi.dbo.UserStatus where userCode = user01 and lockTime is null)
				or not exists (select 1 from manageTaxi.dbo.UserStatus where userCode = user01)
			)
		)
	)
order by user01 desc 
OFFSET @Offset*@pageSize ROWS FETCH NEXT @pageSize ROWS ONLY
