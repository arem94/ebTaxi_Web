Create proc [dbo].[Node_Api_Driver_Check_App]
@appVersion int
,@osType nvarchar(10)
,@osVersion int
,@deviceTime BigInt = null
AS

BEGIN
    declare @isMaintenanceMode int = 0;
    declare @maintenanceModeMessage nvarchar(500) = 'در حال به روز رسانی هستیم تا چند دقیقه دیگر مجدد تلاش فرمایید';
    declare @currentVersion int = 0
    declare @minVersion int = 0
    declare @newChangeContent nvarchar(500) = 'به روز رسانی جدید';
    declare @isUpdateAvailable int = 0;
    declare @isForceUpdate int = 0;
    declare @updateUrl nvarchar(500) = '';
    declare @rulesUrl nvarchar(500) = '';
    declare @privacyPolicyUrl nvarchar(500) = '';
    declare @supportNumber nvarchar(15) = '';
  

    select
		@currentVersion = isnull(versionDriver,0),
		@minVersion= isnull(updateVersionDriver,0),
		@supportNumber=isnull(supportNumber,''),
        @rulesUrl                   =isnull(customerRulesUrl,''),
        @privacyPolicyUrl           =isnull(customerprivacyPolicyUrl,''),
		@updateUrl					=isnull(driverAppUrl,'') 

		from Savabet

    if @appVersion < @currentVersion 
    begin
        set  @isUpdateAvailable = 1
        if @appVersion < @minVersion 
            set @isForceUpdate = 1
    end


	declare @deviceTimeDiff1 int = ABS(dbo.Node_DateTime2Timestamp(getDate()) - 16200 - (@deviceTime/1000))
	declare @deviceTimeDiff2 int = ABS(dbo.Node_DateTime2Timestamp(getDate()) - 12600 - (@deviceTime/1000))
	declare @deviceTimeDiff int = ABS(dbo.Node_DateTime2Timestamp(getUtcDate()) - (@deviceTime/1000))

	declare @isDeviceTimeTrue bit = 0
	if(@deviceTimeDiff<100 or @deviceTimeDiff1 < 100 or @deviceTimeDiff2 <100)
	begin
		set @isDeviceTimeTrue = 1
	end

    select
        @isMaintenanceMode          as isMntc,
        @maintenanceModeMessage     as mntcMsg,
        @isForceUpdate		        as isForceUpdate,
        @isUpdateAvailable          as isUpdateAvailable,
        @updateUrl 		            as updateUrl,
        @rulesUrl			        as rulesUrl,
        @privacyPolicyUrl			as privacyPolicyUrl,
        ''				            as webSiteUrl,
        @newChangeContent	        as newChangeContent,
        @supportNumber		        as supportNumber,
		mapType,
		cast(mapTypeForce as bit) as mapTypeForce,
		osmTileSource,
		cast (changeVoiceEnable  as bit) as changeAlarmEnable,
		@isDeviceTimeTrue as deviceTimeTrue,
		@deviceTimeDiff as deviceTimeDiff
		
	from Savabet
END