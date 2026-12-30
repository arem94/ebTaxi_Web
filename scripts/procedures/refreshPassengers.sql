Create PROCEDURE [dbo].[refreshPassengers]
AS
BEGIN
   truncate table passengersTemp2 
   insert into passengersTemp2(Lat,Long,servicetype,companyCode)
    select  (case when userid=0 then FromLat else lat end) as Lat,
	(case when userid=0 then FromLon else Long end) as Long,
	case when isnull(SerType,0)=2 then 1 else 0 end  ,
	ServiceCompany
	from contactsTemp 
	left outer join Stations on(stid=stcode) 
	where  (Status=0 ) and len(lat)>1

   order by Stcode
   truncate table passengersTemp
   insert into passengersTemp(Lat,Long,servicetype,companyCode)
   select Lat,Long,servicetype,companyCode from passengersTemp2 where passengersTemp2.Lat is not null
end

