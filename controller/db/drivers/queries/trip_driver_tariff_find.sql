declare @tripUUID Uniqueidentifier
declare @oStCode int
declare @carClass int = null
declare @carDegree int = 2
declare @carType int = null

select @oStCode = stCode,@tripUUID = uuid from ContactsTemp where contid = @tripCode 
select @carType = dbo.Node_GetDriverCarType(@driverCode)
select @carClass = CarClass,@carDegree = Degree from Khodro
left outer join carType on TCode = CType where Id = @carCode
declare @lineCode int = dbo.GetLineFromDriverCode(@driverCode)

select top 1 tId as tariffCode,@tripUUID as tripUUID
from tblTariff
where (classCode=(isnull(@carClass,0)) or (isnull(classCode,0)=0) or (isnull(@carClass,0)) = 0)
	and (degree=(isnull(@carDegree,0)) or (isnull(degree,0)=0))
	and (lineCode=isnull(@lineCode,0) or isnull(@lineCode,0)=0 or isnull(lineCode,0)=0)
	and ((@oStCode>=fromSt)and(@oStCode<=toSt) or @oStCode = 0)
 	and (endTime > GETDATE() or endTime is null)
	and (startTime is null or startTime <= GETDATE())
	and (archiveTime is null or archiveTime > getDate());
