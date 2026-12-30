Create   procedure [dbo].[WinReportGetAgencyFuel](
@fromDate char(10)='1400/11/01'
,@toDate char(10)='1400/11/30'
,@type tinyint=0
)
as
begin    
 		 select  semasOstan,semasShahr,ParNo,	name,	 family,	 NatCode,	 Father,	 ShNo,	
		 (case Married when 1 then 'متاهل' when 2 then 'مجرد' end) as   Married,
		 (case Jensiat when 1 then 'مرد' when 2 then 'زن' end) as  Jensiat,	Tel,mobgps,	 Addr,	 Bank,	KartNo as vin	,p2	, p3	, piran,Sheba
		, ph	, tname as cartype	,tname as tip, model , (case Sokht when 1 then 'بنزین' when 2 then 'CNG' when 3 then 'LPG' end) as  Sokht	
		 ,Color		 ,(case CarClass when 1 then 'اقتصادی' when  2 then 'ممتاز' when 3 then  'تشریفات' when 4 then 'تاکسی' end) as CarClass
		 ,BDate,GovNo,BimeNo,BimeDate
		 ,ROW_NUMBER() OVER(ORDER BY ParNo ASC) AS RowNum
		 ,sum( (case when dbo.GetDistancFromTravelRoute(contid) <> 0 then dbo.GetDistancFromTravelRoute(contid) else dbo.GetDistancFromPrice(isnull(Contacts.mabser,0),isnull(stoptime,0)) end)) distanc	
		 ,count(ContId)  as contid
		 ,sum(isnull(mabser,0)) as MabSer 
		 from  Contacts 
		 left outer join Khodro on(Khodro.id=KhodroCode)
		 left outer join Drivers on(Drivers.ParNo=Contacts.hoshCode)
		 left outer join CarType on(CarType.tcode=CType)
		 left outer join Savabet on(Savabet.Savabetid=1)
		 where Status=1 
		 and taxicode is not null 
		 and ParNo is not null 
		 and contdate>=@fromDate
		 and contdate<=@toDate
		 and ( (@type=0) or((@type=1) and (ph='ت'))or((@type=2)and(ph<>'ت')))
          group by  semasOstan,semasShahr,ParNo,		name,	 family,	 NatCode,	 Father,	 ShNo,	
		 (case Married when 1 then 'متاهل' when 2 then 'مجرد' end) ,
		 (case Jensiat when 1 then 'مرد' when 2 then 'زن' end) ,	Tel,mobgps,	 Addr,	 Bank,	KartNo 	,p2	, p3	, piran
		, ph	, tname 	,tname 
		, model , (case Sokht when 1 then 'بنزین' when 2 then 'CNG' when 3 then 'LPG' end) 
		 ,Color
		 ,(case CarClass when 1 then 'اقتصادی' when  2 then 'ممتاز' when 3 then  'تشریفات' when 4 then 'تاکسی' end) 
		 ,Sheba,BDate,GovNo,BimeNo,BimeDate
end
