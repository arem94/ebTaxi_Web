select className,classImage,classDesc,isnull(isDefault,0) as isDefault,classId from CarClass
	where isActive = 1
	order by isDefault 