Create proc [dbo].[Node_Api_Panel_Setting_Tariff_Update_V2]
@userCode int,
@tariffName Varchar(100),
@companyCode int,
@lineCode int,
@classCode int,
@degree int,
@fromSt int,
@toSt int,
@pricePerKM int,
@incomePrice int,
@pricePerStoppingMin int,
@pricePerTrafficMin int,
@pricePerMovingMin int,
@maxStopSpeed int,
@specialPercent int,
@useInTaximeter int,
@useInCustomer int,
@useInOperator int,
@roundNumber int,
@startTime datetime2(7),
@endTime dateTime2(7),
@rules varchar(max),
@tariffCode int
as
begin
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
			begin
				update [dbo].[tblTariff]
				set 	tariffName  = @tariffName ,
						companyCode  = @companyCode ,
						lineCode  = @lineCode ,
						classCode  = @classCode ,
						degree  = @degree ,
						fromSt  = @fromSt ,
						toSt  = @toSt ,
						pricePerKM  = @pricePerKM ,
						incomePrice  = @incomePrice ,
						pricePerStoppingMin  = @pricePerStoppingMin ,
						pricePerTrafficMin = @pricePerTrafficMin,
						pricePerMovingMin  = @pricePerMovingMin ,
						maxStopSpeed  = @maxStopSpeed ,
						specialPercent  = @specialPercent ,
						useInTaximeter  = @useInTaximeter ,
						useInCustomer  = @useInCustomer ,
						useInOperator  = @useInOperator ,
						roundNumber  = @roundNumber ,
						startTime = @startTime,
						endTime = @endTime
				where tId = @tariffCode

				delete from tblTariffRules where tId = @tariffCode
	
				insert into tblTariffRules (tId,conditionCode,fromValue,toValue,priceType,price,userCode)
				select @tariffCode,
				conditionCode,
				[fromValue],
				[toValue],
				[priceType] ,
				[price],
				
				@userCode
				from openjson(@rules)WITH (
					conditionCode INT,
					[fromValue] INT,
					[toValue] INT,
					priceType INT,
					price INT
					

				)
			end
		COMMIT TRANSACTION;
		return 1;
    END TRY
    BEGIN CATCH
            -- سایر خطاها یا اتمام Retry
            INSERT INTO ebLogs.dbo.crashReport
            (
                saveDate, saveTime, type, eventName,
                error, packageName, appVersion
            )
            VALUES
            (
                dbo.GetServerDate(),
                dbo.GetServerTime(),
                'SQL',
                '[Node_Api_Panel_Setting_Tariff_Update_V2]',
                ERROR_MESSAGE(),
                null,
                ERROR_STATE()
            );

            RETURN -1;
    END CATCH
end