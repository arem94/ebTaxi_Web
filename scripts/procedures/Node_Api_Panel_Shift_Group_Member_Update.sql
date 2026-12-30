Create PROC [dbo].[Node_Api_Panel_Shift_Group_Member_Update]
    @userCode INT,
    @shiftGroupCode INT,
    @members DriverCodeType READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- آرشیو کردن رکوردهایی که در لیست جدید نیستند
        UPDATE t
        SET archiveDate = GETDATE(),
            archiveUser = @userCode
        FROM tblShiftGroupDrv t
        WHERE t.shiftGroupCode = @shiftGroupCode
          AND t.archiveDate IS NULL
          AND NOT EXISTS (
                SELECT 1
                FROM @members m
                WHERE m.driverCode = t.driverCode
                  AND m.smartCode = t.smartCode
                  AND t.shiftGroupCode = @shiftGroupCode
            );

        -- اضافه کردن رکوردهای جدیدی که وجود ندارند
        INSERT INTO tblShiftGroupDrv
        (
            shiftGroupCode,
            driverCode,
            smartCode,
            insertDate,
            insertUser
        )
        SELECT
            @shiftGroupCode,
            m.driverCode,
            m.smartCode,
            GETDATE(),
            @userCode
        FROM @members m
        WHERE NOT EXISTS (
            SELECT 1
            FROM tblShiftGroupDrv t
            WHERE t.shiftGroupCode = @shiftGroupCode
              AND t.driverCode = m.driverCode
              AND t.smartCode = m.smartCode
              AND t.archiveDate IS NULL
        );
		select 1 as status ,'با موفقیت افزوده شد' as msg

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
		select 0 as status ,'با خطا مواجه شد' as msg

        ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END