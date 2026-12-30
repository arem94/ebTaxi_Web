CREATE TABLE ebLogs.dbo.BlockingLog
(
    ID BIGINT IDENTITY(1,1) PRIMARY KEY,

    LogTime DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),

    SessionId INT,
    BlockingSessionId INT,

    WaitType NVARCHAR(100),
    WaitTimeMs BIGINT,

    Status NVARCHAR(50),
    Command NVARCHAR(100),

    DatabaseName SYSNAME,

    HostName NVARCHAR(128),
    ProgramName NVARCHAR(256),
    LoginName NVARCHAR(128),

    CpuTimeMs INT,
    TotalElapsedMs INT,
    Reads BIGINT,
    Writes BIGINT,
    LogicalReads BIGINT,

    OpenTransactionCount INT,

    SqlText NVARCHAR(MAX)
);



