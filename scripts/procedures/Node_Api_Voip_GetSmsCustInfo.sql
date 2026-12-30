Create  proc [dbo].[Node_Api_Voip_GetSmsCustInfo]
@tripCode   int
AS
BEGIN
 declare @id int 
  select
  MoshZone as gstMobile,
  Tname carType,
  P3+ph+P2 as plaque ,
  MobCar as drvMobile,
  isnull(dbo.GetTypeSmsCarInfo(),0) as smsType ,
  isnull(dbo.GetExtraCustSms(),'') as smsExtra,
  isnull(dbo.GetSurveyLink(),'') as surveyLink,
  isnull(dbo.GetSafeCallNumber(),'') as safeCallNumber,
  isnull(dbo.GetSmsCostType(),0) as smsCostType,
  encryptId,
  isnull(taxicode,0) drvCode
 from Contacts left outer join Moshtarek on(moshid=moshcode)
 left outer join Khodro on(id=KhodroCode)
 left outer join CarType on (CarType.TCode=Khodro.CType)
 where ContId=@tripCode and contdate=dbo.FN_MiladiToShamsi(GETDATE()) and isnull(finished,0)=0 and status=1 and isnull(taxicode,0)>0
 
end     

