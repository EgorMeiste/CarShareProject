-- 1. Роли пользователей
CREATE TABLE Roles (
    RoleId INT PRIMARY KEY IDENTITY(1,1),
    RoleName NVARCHAR(50) NOT NULL UNIQUE
);

-- 2. Пользователи (клиенты, менеджеры, администраторы)
CREATE TABLE Users (
    UserId INT PRIMARY KEY IDENTITY(1,1),
    RoleId INT NOT NULL,
    FullName NVARCHAR(150) NOT NULL,
    Email NVARCHAR(100) NOT NULL UNIQUE,
    Phone NVARCHAR(20) NOT NULL,
    PasswordHash NVARCHAR(256) NOT NULL,
    IsBlocked BIT NOT NULL DEFAULT 0,
    AccessFailedCount INT NOT NULL DEFAULT 0,
    LockoutEnd DATETIME2 NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Users_Roles FOREIGN KEY (RoleId) REFERENCES Roles(RoleId)
);

-- 3. Водительские удостоверения
CREATE TABLE DriverLicenses (
    LicenseId INT PRIMARY KEY IDENTITY(1,1),
    UserId INT NOT NULL UNIQUE,
    SeriesAndNumber NVARCHAR(20) NOT NULL,
    PhotoPath NVARCHAR(255) NOT NULL,
    VerificationStatus NVARCHAR(30) NOT NULL DEFAULT N'На проверке',
    VerifiedByManagerId INT NULL,
    RejectionReason NVARCHAR(255) NULL,
    CONSTRAINT FK_DriverLicenses_Users FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE CASCADE,
    CONSTRAINT FK_DriverLicenses_Managers FOREIGN KEY (VerifiedByManagerId) REFERENCES Users(UserId) ON DELETE NO ACTION,
    CONSTRAINT CK_DriverLicenses_Status CHECK (VerificationStatus IN (N'На проверке', N'Одобрено', N'Отклонено'))
);

-- 4. Автомобили
CREATE TABLE Cars (
    CarId INT PRIMARY KEY IDENTITY(1,1),
    Brand NVARCHAR(50) NOT NULL,
    Model NVARCHAR(50) NOT NULL,
    LicensePlate NVARCHAR(15) NOT NULL UNIQUE,
    VinCode NVARCHAR(17) NOT NULL UNIQUE,
    Year INT NOT NULL,
    CarClass NVARCHAR(30) NOT NULL,
    Transmission NVARCHAR(20) NOT NULL,
    HourlyRate DECIMAL(10, 2) NOT NULL,
    Mileage INT NOT NULL,
    Status NVARCHAR(30) NOT NULL DEFAULT N'Свободен',
    Latitude FLOAT NOT NULL,
    Longitude FLOAT NOT NULL,
    PhotoPath NVARCHAR(255) NOT NULL,
    CONSTRAINT CK_Cars_HourlyRate CHECK (HourlyRate >= 0),
    CONSTRAINT CK_Cars_Mileage CHECK (Mileage >= 0),
    CONSTRAINT CK_Cars_Status CHECK (Status IN (N'Свободен', N'В аренде', N'На техобслуживании', N'Списан'))
);

-- 5. Аренды
CREATE TABLE Rentals (
    RentalId INT PRIMARY KEY IDENTITY(1,1),
    UserId INT NOT NULL,
    CarId INT NOT NULL,
    StartTime DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    EndTime DATETIME2 NULL,
    FixedHourlyRate DECIMAL(10, 2) NOT NULL,
    TotalCost DECIMAL(10, 2) NULL,
    Status NVARCHAR(20) NOT NULL DEFAULT N'Активна',
    CONSTRAINT FK_Rentals_Users FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE NO ACTION,
    CONSTRAINT FK_Rentals_Cars FOREIGN KEY (CarId) REFERENCES Cars(CarId) ON DELETE NO ACTION,
    CONSTRAINT CK_Rentals_Status CHECK (Status IN (N'Активна', N'Завершена'))
);

-- 6. Журнал обслуживания, заправок и штрафов
CREATE TABLE CarIncidents (
    IncidentId INT PRIMARY KEY IDENTITY(1,1),
    CarId INT NOT NULL,
    CreatedByAdminId INT NOT NULL,
    EventType NVARCHAR(30) NOT NULL,
    Description NVARCHAR(255) NOT NULL,
    Amount DECIMAL(10, 2) NULL,
    EventDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_CarIncidents_Cars FOREIGN KEY (CarId) REFERENCES Cars(CarId) ON DELETE CASCADE,
    CONSTRAINT FK_CarIncidents_Admins FOREIGN KEY (CreatedByAdminId) REFERENCES Users(UserId) ON DELETE NO ACTION,
    CONSTRAINT CK_CarIncidents_EventType CHECK (EventType IN (N'Штраф', N'Заправка', N'ТО'))
);

-- 7. Системный журнал
CREATE TABLE AuditLogs (
    LogId INT PRIMARY KEY IDENTITY(1,1),
    AdminId INT NOT NULL,
    TargetUserId INT NOT NULL,
    Action NVARCHAR(255) NOT NULL,
    Timestamp DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_AuditLogs_Admins FOREIGN KEY (AdminId) REFERENCES Users(UserId) ON DELETE NO ACTION,
    CONSTRAINT FK_AuditLogs_TargetUsers FOREIGN KEY (TargetUserId) REFERENCES Users(UserId) ON DELETE NO ACTION
);

-- Начальное заполнение справочника ролей
INSERT INTO Roles (RoleName) VALUES 
(N'Клиент'),
(N'Менеджер'),
(N'Администратор');
