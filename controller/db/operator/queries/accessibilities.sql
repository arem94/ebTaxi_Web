select id,title,isnull(withoutDestination,0)  as withoutDestination from tblAccessibilities
	where showOperator = 1
	and 
	(classCode is null or @classCode in (select value from string_split(classCode,',')))
	order by sortOrder desc