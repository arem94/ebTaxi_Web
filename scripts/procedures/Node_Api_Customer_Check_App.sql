Create proc [dbo].[Node_Api_Customer_Check_App]

    @appVersion int
,
    @osType nvarchar(10)
,
    @osVersion int
,
    @styleVersion int = 0

AS

BEGIN
    declare @isMaintenanceMode bit = 0;
    declare @maintenanceModeMessage nvarchar(500) = '';

    declare @currentVersion int = 0
    declare @minVersion int = 0
    declare @newChangeContent nvarchar(500) = '';
    declare @isUpdateAvailable bit = 0;
    declare @isForceUpdate bit = 0;
    declare @updateUrl nvarchar(500);

    declare @currentStyleVersion int = 0;
    declare @appStyleContent varchar(4000);
    declare @gMapLightStyleContent varchar(4000);
    declare @gMapDarkStyleContent varchar(4000);
	declare @mapConfig varchar(200);

    declare @singleTrip bit = 1;
    declare @isForceExistCar bit = 1;
    declare @instagramId nvarchar(500) = '';
    declare @telegramId nvarchar(500)=  '';
    declare @whatsAppId nvarchar(500)= '';
    declare @rubikaId nvarchar(500)= '';
    declare @eitaaId nvarchar(500)= '';
    declare @webSiteUrl nvarchar(500) =  '';
    declare @rulesUrl nvarchar(500) = '';
    declare @privacyPolicyUrl nvarchar(500) = '';

    declare @supportNumber nvarchar(15) = '';
    declare @msgTitle varchar(70) = '';
    declare @msgContent varchar(300) = '';
    declare @msgImage varchar(500) = '';
    declare @msgLink varchar(500) = '';
    declare @haveMsg bit = 1;

    declare @reviewPriceCust tinyint=0;
    declare @reviewPriceDesc varchar(100);

    declare @searchRange tinyint = 30;
    declare @minMapZoomAccuracy decimal(4,2) = 14.5;

    --time between check status by api
    declare @checkStatusApiTime int = 15;

    --sms auto fill type 0:fill by app hash code 1:fill by allow button -1:disable autofill
    declare @smsAutofill int = 0;



    if not exists
    (

	    select TOP 1
        isnull(name,'')
    from Bulletin
    where forCustomers=1
        and(dbo.GetServerDate()+dbo.GetServerTime()>=startDate+startTime)
        and(dbo.GetServerDate()+dbo.GetServerTime()<=endDate+endTime)
        and prioroty = 1

    order by id desc

	) set @haveMsg = 0
	else
        select TOP 1
        @msgTitle           = isnull(name,''),
        @msgContent         = isnull(description,''),
        @msgImage           = isnull(picUrl,''),
        @msgLink            = isnull(webLinkUrl,'')
    from Bulletin
    where forCustomers=1
        and(dbo.GetServerDate()+dbo.GetServerTime()>=startDate+startTime)
        and(dbo.GetServerDate()+dbo.GetServerTime()<=endDate+endTime)
        and prioroty = 1
    order by id desc

    select
        @isMaintenanceMode          =customerMaintenanceModeActive,
        @maintenanceModeMessage     =customerMaintenanceModeMessage,
        @currentVersion             =customerCurrentAppVersion,
        @minVersion                 =customerMinAppVersion,
        @newChangeContent           =customerNewChangeContent,
        @currentStyleVersion        =customerCurrentAppStyleVersion,
        @appStyleContent            =customerAppStyleContent,
        @gMapLightStyleContent      =customergMapLightStyleContent,
        @gMapDarkStyleContent       =customergMapDarkStyleContent,
        @supportNumber              =supportNumberCustomer,
        @webSiteUrl                 =webSiteUrl,
        @instagramId                =instagramIdCustomer,
        @telegramId                 =telegramIdCustomer,
        @whatsAppId                 =whatsAppIdCustomer,
        @rubikaId                   =rubikaIdCustomer,
        @eitaaId                    =eitaaIdCustomer,
        @rulesUrl                   =isnull(customerRulesUrl,''),
        @privacyPolicyUrl           =isnull(customerprivacyPolicyUrl,''),
        @reviewPriceCust            =isnull(reviewPriceCust,''),
        @checkStatusApiTime         =customerCheckStatusApiTime,
        @smsAutofill                =customerSmsAutofill,
		@mapConfig					=customerMapConfig,
        @updateUrl                  =customerAppLink
    from Savabet

    select @reviewPriceDesc=rPErrorDesc
    from ReviewPriceItems
    where rPId=@reviewPriceCust

    if @appVersion < @currentVersion 
    begin
        set  @isUpdateAvailable = 1
        if @appVersion < @minVersion 
            set @isForceUpdate = 1
    end

    --reduce responce size
    if @styleVersion >= @currentStyleVersion
    BEGIN
        set @appStyleContent = null;
        set @gMapLightStyleContent = null;
        set @gMapDarkStyleContent = null;
    END

    if @isMaintenanceMode = 0 
    BEGIN
        set @maintenanceModeMessage = null;
    END

    select
        @isMaintenanceMode          as isMntc,
        @maintenanceModeMessage     as mntcMsg,
        @isForceUpdate		        as isForceUpdate,
        @isUpdateAvailable          as isUpdateAvailable,
        @updateUrl 		            as updateUrl,
        @rulesUrl			        as rulesUrl,
        @privacyPolicyUrl			as privacyPolicyUrl,
        @singleTrip 		        as singleTrip,
        @isForceExistCar	        as isForceExistCar,
        @instagramId		        as instagramId,
        @telegramId 		        as telegramId,
        @whatsAppId 		        as whatsAppId,
        @rubikaId			        as rubikaId,
        @eitaaId			        as eitaaId,
        @webSiteUrl		            as webSiteUrl,
        @newChangeContent	        as newChangeContent,
        @supportNumber		        as supportNumber,
        @msgTitle			        as msgTitle,
        @msgContent		            as msgContent,
        @msgImage			        as msgImage,
        @msgLink                    as msgLink,
        @haveMsg			        as haveMsg,
        @reviewPriceCust            as revPriceTyp,
        @reviewPriceDesc            as revPriceDsc,
        @currentStyleVersion        as styleVer,
        @appStyleContent            as appStyle,
        @gMapLightStyleContent      as gMapLStyle,
        @gMapDarkStyleContent       as gMapDStyle,
        @searchRange                as searchRng,
        @minMapZoomAccuracy         as mapZoomAcc,
        @checkStatusApiTime         as chkTime,
        @smsAutofill                as smsAutofill,
        @mapConfig					as mapConfig
END