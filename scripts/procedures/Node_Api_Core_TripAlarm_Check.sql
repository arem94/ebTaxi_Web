Create PROC [dbo].[Node_Api_Core_TripAlarm_Check]
AS
BEGIN

    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @now DATETIME2(7) = GETDATE();
        DECLARE @priod INT;
        DECLARE @internalDistance INT = 3000;

        ---------------------------------------------
        -- حذف pushهای منقضی یا نامعتبر
        ---------------------------------------------
        DELETE FROM [dbo].[tblPush] WITH (ROWLOCK, READPAST)
        OUTPUT 
            deleted.receiver,
            deleted.msgText,
            deleted.sendTime,
            NULL,
            deleted.ttl,
            deleted.chanel,
            deleted.seenTime,
            deleted.[policy],
            deleted.tripCode
        INTO [EbLogs].[dbo].[tblPush]
        WHERE DATEADD(SECOND, ttl, sendTime) < @now
           OR receiver IS NULL;

        ---------------------------------------------
        -- حذف آلارم‌های قدیمی و آرشیو در لاگ
        ---------------------------------------------
        DELETE FROM [dbo].[tblTripAlarm]
        OUTPUT 
            deleted.[tripCode],
            deleted.[policy],
            deleted.[processTime],
            deleted.[sendTo],
            deleted.[saveTime],
            deleted.[stCode],
			deleted.[tripUUID]
        INTO [dbo].[tblTripAlarmLogs]
        WHERE tripCode NOT IN (
            SELECT DISTINCT tripCode FROM tblTripAlarm WHERE sendTo IS NULL
        );

        ---------------------------------------------
        -- دریافت زمان سررسید از جدول ثابت‌ها
        ---------------------------------------------
        SELECT @priod = -ISNULL(AutoServiceiDeadlineTimeT1, 30) FROM savabet;
        SELECT @internalDistance = internalDistance FROM savabet;

        ---------------------------------------------
        -- تخصیص راننده برای سفرهای بدون راننده
        ---------------------------------------------
        UPDATE tblTripAlarm
        SET sendTo = [dbo].[Node_FindStDriverByPolicy]([policy], tripCode, stCode, eshCode, tripType, '')
        WHERE sendTo IS NULL
          AND processTime < GETDATE();

        ---------------------------------------------
        -- فعال‌سازی وضعیت FreeService در تماس‌ها
        ---------------------------------------------
        UPDATE contacts
        SET FreeService = 1
        WHERE contId IN (
            SELECT tripCode FROM tblTripAlarm WHERE sendTo IS NOT NULL AND policy LIKE '%F%'
        );

        UPDATE contactsTemp
        SET FreeService = 1
        WHERE contId IN (
            SELECT tripCode FROM tblTripAlarm WHERE sendTo IS NOT NULL AND policy LIKE '%F%'
        );

        ---------------------------------------------
        -- بازسازی passengersTemp
        ---------------------------------------------
        TRUNCATE TABLE passengersTemp;

        INSERT INTO passengersTemp (lat, [long], servicetype, companyCode)
        SELECT 
            isnull(fromLat, lat) as lat,
            isnull(fromLon , [long]) as long,
            CASE WHEN gender = 0 THEN 1 ELSE 0 END,
            ServiceCompany
        FROM ContactsTemp 
        LEFT JOIN Stations ON stCode = StId
        WHERE FreeService = 1 AND [status] = 0
        GROUP BY  isnull(fromLat, lat),  isnull(fromLon , [long]), gender, ServiceCompany;
        ---------------------------------------------
        -- بروزرسانی اولویت برای سفرهای بدون راننده
        ---------------------------------------------
        ;WITH cteRowNumber AS (
            SELECT *,
                   ROW_NUMBER() OVER (PARTITION BY tripCode ORDER BY id DESC) AS RowNum
            FROM tblTripAlarm
            WHERE sendTo IS NOT NULL
        )
        UPDATE tblTripAlarm
        SET processTime = DATEADD(SECOND, @priod, processTime)
        WHERE tripCode IN (
                SELECT DISTINCT tripCode 
                FROM tblTripAlarm 
                WHERE tripCode IN (
                    SELECT tripCode FROM cteRowNumber WHERE RowNum = 1 AND ISNULL(sendTo,'')='NOT_FIND'
                )
                AND tripCode IN (
                    SELECT tripCode FROM tblTripAlarm WHERE sendTo IS NULL
                )
        )
        AND sendTo IS NULL;

        ---------------------------------------------
        -- درج پیام برای رانندگان (غیر آزاد)
        ---------------------------------------------
        INSERT INTO [dbo].[tblPush]
           ([receiver], [msgText], [sendTime], [ttl], [chanel], [policy], tripCode)
        SELECT
            [value],
            pushMessage,
            GETDATE(),
            50,
            'driver',
            [policy],
            [tripCode]
        FROM tblTripAlarm 
        LEFT JOIN ContactsTemp ON contid = tripCode
        CROSS APPLY STRING_SPLIT(sendTo, ',')
        WHERE [value] <> 'NOT_FIND'
          AND [value] IS NOT NULL
          AND ISNULL(isSend, 0) = 0
          AND [policy] NOT LIKE '%F%'
          AND (
                [policy] NOT IN ('AN1','1','2','3','4','5','6','7','8')
                OR (
                    [policy] IN ('AN1','1','2','3','4','5','6','7','8')
                    AND (
                        CASE WHEN ISNUMERIC([value]) = 1 THEN [dbo].[Node_CheckAutoAcceptByDriverCode](CAST([value] AS INT)) ELSE 0 END = 0
                        --OR
                        --(CASE WHEN ISNUMERIC([value]) = 1 THEN [dbo].[Node_isDriverLongTimeWaiting](CAST(sendTo AS INT)) ELSE 1 END = 1 AND calcDistance < @internalDistance)
                    )
                )
                or [dbo].[Node_DriverHaveTripAccessibility_Importance] (contid,CAST(sendTo AS INT)) = 0
				or [dbo].[Node_DriverIsLeave](CAST(sendTo AS INT)) = 1
          );

        ---------------------------------------------
        -- درج پیام برای رانندگان (آزاد)
        ---------------------------------------------
        INSERT INTO [dbo].[tblPush]
           ([receiver], [msgText], [sendTime], [ttl], [chanel], [policy], tripCode)
        SELECT
            [value],
            pushMessage,
            GETDATE(),
            15,
            'driver',
            [policy],
            [tripCode]
        FROM tblTripAlarm  
        CROSS APPLY STRING_SPLIT(sendTo, ',')
        WHERE [value] <> 'NOT_FIND'
          AND [value] IS NOT NULL
          AND ISNULL(isSend, 0) = 0
          AND [policy] LIKE '%F%';

        ---------------------------------------------
        -- درج سفرهای AutoAccept
        ---------------------------------------------
        INSERT INTO [dbo].[tblAutoAcceptTrip] (driverCode, tripCode)
        SELECT 
            sendTo,
            tripCode
        FROM tblTripAlarm  
        LEFT JOIN ContactsTemp ON contid = tripCode
		left outer join Stations on tblTripAlarm.stCode = stID
        WHERE sendTo <> 'NOT_FIND'
          AND sendTo IS NOT NULL
          AND (
                [policy] IN ('AN1','1','2','3','4','5','6','7','8') 
                or
                ([policy] IN ('J1','J2') and isnull(alternativeAutoAcceptEnable,0) = 1)
               
          )
          and [dbo].[Node_DriverHaveTripAccessibility_Importance] (contid,CAST(sendTo AS INT)) = 1
          AND ISNULL(isSend, 0) = 0
          AND [dbo].[Node_CheckAutoAcceptByDriverCode](CAST(sendTo AS INT)) = 1
		  AND [dbo].[Node_DriverIsLeave](CAST(sendTo AS INT)) = 0
          

    --      AND (
    --            --([dbo].[Node_isDriverLongTimeWaiting](CAST(sendTo AS INT)) = 0)
    --            --OR 
				--calcDistance > @internalDistance
    --          );
        ---------------------------------------------
        -- بروزرسانی وضعیت ارسال
        ---------------------------------------------
        EXEC dbo.[Node_Api_Core_Driver_Report_Check];

        UPDATE tblTripAlarm
        SET isSend = 1
        WHERE sendTo <> 'NOT_FIND'
          AND sendTo IS NOT NULL;

        ---------------------------------------------
        -- پایان موفق تراکنش
        ---------------------------------------------
        COMMIT TRANSACTION;
        RETURN 1;
    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE 
            @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE(),
            @ErrorSeverity INT = ERROR_SEVERITY(),
            @ErrorState INT = ERROR_STATE();
		insert into  ebLogs.dbo.crashReport (saveDate,saveTime,type,eventName,error) values (dbo.GetServerDate(),dbo.GetServerTime(),'SQL','Node_Api_Core_TripAlarm_Check',@ErrorMessage)
        RETURN -1;
    END CATCH

END
