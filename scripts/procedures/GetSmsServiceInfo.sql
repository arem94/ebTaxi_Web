Create proc [dbo].[GetSmsServiceInfo]
@encryptId   varchar(10)
AS
BEGIN
 select top 1 MoshZone,Tname,P3+ph+P2 as plak ,MobCar,isnull(dbo.GetTypeSmsCarInfo(),0) as smsType 
 ,isnull(dbo.GetExtraCustSms(),'') as smsExtra
 ,isnull(dbo.GetSurveyLink(),'') as surveyLink
 ,isnull(dbo.GetSafeCallNumber(),'') as SafeCallNumber
 ,isnull(dbo.GetSmsCostType(),0) as smsCostType
 ,encryptId as encId
 ,Contacts.taxicode as taxiCode
 from Contacts left outer join Moshtarek on(moshid=moshcode)
 left outer join Khodro on(id=KhodroCode)
 left outer join CarType on (CarType.TCode=Khodro.CType)
 where encryptId=@encryptId -- and taxicode=@driverCode
 order by contid desc

end     

