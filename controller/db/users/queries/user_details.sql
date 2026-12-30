select
	user01 as userCode,
	t1.username,
	dbo.Node_Decrypt(t6.[password]) as [password],
	dbo.Node_Decrypt(t6.[password]) as [passwordCheck],
	isNull(twoStepVerify,0)  as twoStepVerify,
	user04 as fullName,
	user05 as mobile,
	address,
	shebaNumber as iban,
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
			where userCode = user01 
			order by reqTime desc
		)
	) headerText,
	lastLoggin,
	1 AS isActive,
	relation,
	natCode,
		enableTrackingFeedback,

	t1.companyCode,
	t4.groupCode as userGroupCode,
	t5.groupName as accessLevelStr,

	lineCode,
	ipFilter,
	userSip,
	defStCode,
	enableManageCompanyAccess,
	enableListenCall,
	enableDirectCall,
	enableViewStations,
	enableSendServiceToTaxi,
	enableSupport,
	unauthorizedQue,
	mandatoryQue,
	isnull(enablePanel,0) as enablePanel ,
	lockStatusDesc as lockStatusStr,
	cast(case when lockStatusCode is null then 0 else 1 end  as bit) as isLocked,
	lockStatusCode,
	concat(statusStr,' ',dbo.Node_2ShamsiDate(reqTime),' ',dbo.Node_2Time(reqTime)) as lastLogginStatusStr,
	reqTime as lastLogginTime

from  ManageTaxi.dbo.Users t1
OUTER APPLY (
    SELECT TOP 1 *
    FROM ManageTaxi.dbo.UserLogginLogs p
    WHERE t1.user01 = p.userCode
    ORDER BY p.id DESC
) t2
OUTER APPLY (
    SELECT TOP 1 *
    FROM ManageTaxi.dbo.UserStatus p
    WHERE t1.user01 = p.userCode
    ORDER BY p.id DESC
) t3
left outer join tblUserGroup t4 on user01= t4.userCode 
left outer join tblGroups t5 on groupCode  = gId
left outer join ManageTaxi.dbo.UserPassword t6 on t6.userCode = t1.user01 and archiveTime is null

where user01 = @userCode