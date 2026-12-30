Create proc [dbo].[Node_Api_Panel_Trip_last100Service]
@userCode int=0
As
Begin
	   select top 100 status,stCode,chCode,MoshName,rtrim(sharh)+''+isnull(MoshZone,'')+' '+MoshAddr+dbo.GetZang(ContId) as addr 
	   ,maghsad, case when isnull(FreeService,2)=1 and UserChId>0 and (Status=1) then 'دستی'
	    when isnull(FreeService,2)=1 and UserChId=0   then 'آزاد'
		when PushTaxi1>0 and isnull(FreeService,2)=0   then 'اتومات'
		when status=6 then 'کنسل'
		when Presence=1 then 'حضوری'
		end as typeStatus 
    	,case when isnull(FreeService,2)=1 and UserChId>0 and (Status=1) then 1 when isnull(FreeService,2)=1 and UserChId=0   then 2 when PushTaxi1>0 and isnull(FreeService,2)=0   then 3 when status=6 then 4 end as typeStatusInt 
        from Contacts left outer join Moshtarek on(MoshID=MoshCode)
        where (status=1 or status=3 or status=4 or status=6 or status=7 or status=8 or status=9 or status=10 or status=11 or status=12 or status=13) and taxicode is not null 
        and ((isnull(@userCode,0)=0) or( UserChId=@userCode))
        order by SendDate desc,SendTime desc

end