CREATE TRIGGER trg_AfterDelete_TripLost
ON tblTripsLost
AFTER DELETE
AS
BEGIN
    INSERT INTO ebLogs.dbo.tblTripsLost (opCode,formData,checkTime,actionTime)
    SELECT d.opCode, d.formData, d.checkTime, GETDATE()
    FROM DELETED d;
END;

