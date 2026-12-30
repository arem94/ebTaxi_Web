Create proc [dbo].[Node_Api_Operator_Trip_Addresses_Add]
(@addresses [AddressModelV4] READONLY,
@custCode int)
AS
begin
	
	SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
		
			DECLARE @Result TABLE (
				addressId INT,
				mergeAction NVARCHAR(10),
				rowId int
			);
			MERGE tblAddresses AS target
			USING (
				SELECT
					rowId,
					fullAddress as fullAddress,
					dbo.Node_AddressHash(fullAddress) as hashAddress,
					findAddress,
					lat,
					lng,
					neighbourhood,
					nLat,
					nLng
				FROM @addresses
			) AS source
			ON target.hashAddress = source.hashAddress
		
			WHEN NOT MATCHED THEN 
				INSERT (
					fullAddress,
					findAddress,
					lat,
					lng,
					neighbourhood,
					nLat,
					nLng,
					custCode,
					saveDate
				)
				VALUES (
					source.fullAddress,
					source.findAddress,
					source.lat,
					source.lng,
					source.neighbourhood,
					source.nLat,
					source.nLng,
					@custCode,
					GETDATE()
				)
			WHEN MATCHED THEN 
				UPDATE SET target.saveDate = getDate()  -- No-Op

			OUTPUT 
				inserted.aid as addressId,       -- هم برای INSERT هم MATCH مقدار دارد
				$action,             -- INSERT یا MATCH
				source.rowId
			INTO @Result;

	
			
			select * from @Result


		COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE 
            @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE(),
            @ErrorSeverity INT = ERROR_SEVERITY(),
            @ErrorState INT = ERROR_STATE();
		insert into  ebLogs.dbo.crashReport (saveDate,saveTime,type,eventName,error,packageName,appVersion) values (dbo.GetServerDate(),dbo.GetServerTime(),'SQL','Node_Api_Operator_Trip_Address_Add',@ErrorMessage,null,@ErrorState)
        RETURN -1;
    END CATCH
end