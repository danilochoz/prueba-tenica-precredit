-- 01_PruebaTecnica.sql
-- Base de datos y procedimientos almacenados para la prueba técnica

CREATE DATABASE PerfilesDB;
GO
USE PerfilesDB;
GO

CREATE TABLE dbo.Departamentos (
    DepartamentoId INT IDENTITY(1,1) PRIMARY KEY,
    Nombre NVARCHAR(150) NOT NULL,
    Descripcion NVARCHAR(500) NULL,
    IsActive BIT NOT NULL DEFAULT(1),
    CreatedAt DATETIME NOT NULL DEFAULT(GETDATE()),
    ModifiedAt DATETIME NULL
);
GO

CREATE TABLE dbo.Empleados (
    EmpleadoId INT IDENTITY(1,1) PRIMARY KEY,
    Nombres NVARCHAR(250) NOT NULL,
    DPI NVARCHAR(25) NOT NULL,
    FechaNacimiento DATE NOT NULL,
    Sexo CHAR(1) NOT NULL,
    FechaIngreso DATE NOT NULL,
    Edad INT NOT NULL,
    Direccion NVARCHAR(500) NULL,
    NIT NVARCHAR(50) NULL,
    DepartamentoId INT NOT NULL,
    IsActive BIT NOT NULL DEFAULT(1),
    CreatedAt DATETIME NOT NULL DEFAULT(GETDATE()),
    ModifiedAt DATETIME NULL,
    CONSTRAINT FK_Empleados_Departamentos FOREIGN KEY (DepartamentoId)
        REFERENCES dbo.Departamentos(DepartamentoId)
);
GO

CREATE FUNCTION dbo.CalcularEdad(@FechaNacimiento DATE, @FechaReferencia DATE)
RETURNS INT
AS
BEGIN
    DECLARE @edad INT;
    SELECT @edad = DATEDIFF(YEAR, @FechaNacimiento, @FechaReferencia)
        - CASE WHEN (MONTH(@FechaNacimiento) > MONTH(@FechaReferencia))
                  OR (MONTH(@FechaNacimiento) = MONTH(@FechaReferencia) AND DAY(@FechaNacimiento) > DAY(@FechaReferencia))
               THEN 1 ELSE 0 END;
    RETURN @edad;
END;
GO

CREATE PROCEDURE dbo.sp_CreateDepartamento
    @Nombre NVARCHAR(150),
    @Descripcion NVARCHAR(500) = NULL,
    @IsActive BIT = 1,
    @NewId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF LTRIM(RTRIM(ISNULL(@Nombre, ''))) = ''
    BEGIN
        RAISERROR('El nombre del departamento es obligatorio.', 16, 1);
        RETURN;
    END

    INSERT INTO dbo.Departamentos (Nombre, Descripcion, IsActive)
    VALUES (@Nombre, @Descripcion, @IsActive);

    SET @NewId = SCOPE_IDENTITY();
END;
GO

CREATE PROCEDURE dbo.sp_UpdateDepartamento
    @DepartamentoId INT,
    @Nombre NVARCHAR(150),
    @Descripcion NVARCHAR(500) = NULL,
    @IsActive BIT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Departamentos WHERE DepartamentoId = @DepartamentoId)
    BEGIN
        RAISERROR('Departamento no existe.', 16, 1);
        RETURN;
    END

    UPDATE dbo.Departamentos
    SET Nombre = @Nombre,
        Descripcion = @Descripcion,
        IsActive = @IsActive,
        ModifiedAt = GETDATE()
    WHERE DepartamentoId = @DepartamentoId;

    IF @IsActive = 0
    BEGIN
        UPDATE dbo.Empleados
        SET IsActive = 0, ModifiedAt = GETDATE()
        WHERE DepartamentoId = @DepartamentoId;
    END
END;
GO

CREATE PROCEDURE dbo.sp_GetDepartamentos
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DepartamentoId, Nombre, Descripcion, IsActive, CreatedAt, ModifiedAt
    FROM dbo.Departamentos
    ORDER BY Nombre;
END;
GO

CREATE PROCEDURE dbo.sp_CreateEmpleado
    @Nombres NVARCHAR(250),
    @DPI NVARCHAR(25),
    @FechaNacimiento DATE,
    @Sexo CHAR(1),
    @FechaIngreso DATE,
    @Direccion NVARCHAR(500) = NULL,
    @NIT NVARCHAR(50) = NULL,
    @DepartamentoId INT,
    @NewId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF LTRIM(RTRIM(ISNULL(@Nombres, ''))) = ''
    BEGIN
        RAISERROR('Nombres es obligatorio.', 16, 1); RETURN;
    END
    IF LTRIM(RTRIM(ISNULL(@DPI, ''))) = ''
    BEGIN
        RAISERROR('DPI es obligatorio.', 16, 1); RETURN;
    END
    IF @FechaNacimiento IS NULL
    BEGIN
        RAISERROR('Fecha de nacimiento es obligatoria.', 16, 1); RETURN;
    END
    IF @FechaIngreso IS NULL
    BEGIN
        RAISERROR('Fecha de ingreso es obligatoria.', 16, 1); RETURN;
    END
    IF NOT EXISTS (SELECT 1 FROM dbo.Departamentos WHERE DepartamentoId = @DepartamentoId)
    BEGIN
        RAISERROR('Departamento no existe.', 16, 1); RETURN;
    END

    DECLARE @deptIsActive BIT;
    SELECT @deptIsActive = IsActive FROM dbo.Departamentos WHERE DepartamentoId = @DepartamentoId;

    DECLARE @edad INT = dbo.CalcularEdad(@FechaNacimiento, GETDATE());
    IF @edad < 0 OR @edad > 120
    BEGIN
        RAISERROR('Fecha de nacimiento inválida.', 16, 1); RETURN;
    END

    DECLARE @isActive BIT = CASE WHEN @deptIsActive = 1 THEN 1 ELSE 0 END;

    INSERT INTO dbo.Empleados
        (Nombres, DPI, FechaNacimiento, Sexo, FechaIngreso, Edad, Direccion, NIT, DepartamentoId, IsActive)
    VALUES
        (@Nombres, @DPI, @FechaNacimiento, @Sexo, @FechaIngreso, @edad, @Direccion, @NIT, @DepartamentoId, @isActive);

    SET @NewId = SCOPE_IDENTITY();
END;
GO

CREATE PROCEDURE dbo.sp_UpdateEmpleado
    @EmpleadoId INT,
    @Nombres NVARCHAR(250),
    @DPI NVARCHAR(25),
    @FechaNacimiento DATE,
    @Sexo CHAR(1),
    @FechaIngreso DATE,
    @Direccion NVARCHAR(500) = NULL,
    @NIT NVARCHAR(50) = NULL,
    @DepartamentoId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Empleados WHERE EmpleadoId = @EmpleadoId)
    BEGIN
        RAISERROR('Empleado no encontrado.', 16, 1); RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Departamentos WHERE DepartamentoId = @DepartamentoId)
    BEGIN
        RAISERROR('Departamento no existe.', 16, 1); RETURN;
    END

    DECLARE @deptIsActive BIT;
    SELECT @deptIsActive = IsActive FROM dbo.Departamentos WHERE DepartamentoId = @DepartamentoId;

    DECLARE @edad INT = dbo.CalcularEdad(@FechaNacimiento, GETDATE());
    IF @edad < 0 OR @edad > 120
    BEGIN
        RAISERROR('Fecha de nacimiento inválida.', 16, 1); RETURN;
    END

    DECLARE @isActive BIT = CASE WHEN @deptIsActive = 1 THEN 1 ELSE 0 END;

    UPDATE dbo.Empleados
    SET Nombres = @Nombres,
        DPI = @DPI,
        FechaNacimiento = @FechaNacimiento,
        Sexo = @Sexo,
        FechaIngreso = @FechaIngreso,
        Edad = @edad,
        Direccion = @Direccion,
        NIT = @NIT,
        DepartamentoId = @DepartamentoId,
        IsActive = @isActive,
        ModifiedAt = GETDATE()
    WHERE EmpleadoId = @EmpleadoId;
END;
GO

CREATE PROCEDURE dbo.sp_GetEmpleados
    @DepartamentoId INT = NULL,
    @IsActive BIT = NULL,
    @FechaIngresoDesde DATE = NULL,
    @FechaIngresoHasta DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT E.EmpleadoId, E.Nombres, E.DPI, E.FechaNacimiento, E.Sexo, E.FechaIngreso,
           E.Edad, E.Direccion, E.NIT, E.DepartamentoId, D.Nombre AS DepartamentoNombre, E.IsActive, E.CreatedAt, E.ModifiedAt,
           DATEDIFF(YEAR, E.FechaIngreso, GETDATE())
             - CASE WHEN (MONTH(E.FechaIngreso) > MONTH(GETDATE())) OR (MONTH(E.FechaIngreso)=MONTH(GETDATE()) AND DAY(E.FechaIngreso)>DAY(GETDATE())) THEN 1 ELSE 0 END AS TiempoAnios,
           FLOOR(DATEDIFF(DAY, E.FechaIngreso, GETDATE())/30.4375) AS TiempoMesesApprox
    FROM dbo.Empleados E
    INNER JOIN dbo.Departamentos D ON E.DepartamentoId = D.DepartamentoId
    WHERE (@DepartamentoId IS NULL OR E.DepartamentoId = @DepartamentoId)
      AND (@IsActive IS NULL OR E.IsActive = @IsActive)
      AND (@FechaIngresoDesde IS NULL OR E.FechaIngreso >= @FechaIngresoDesde)
      AND (@FechaIngresoHasta IS NULL OR E.FechaIngreso <= @FechaIngresoHasta)
    ORDER BY D.Nombre, E.Nombres;
END;
GO

CREATE PROCEDURE dbo.sp_GetEmpleadoById
    @EmpleadoId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT E.EmpleadoId, E.Nombres, E.DPI, E.FechaNacimiento, E.Sexo, E.FechaIngreso,
           E.Edad, E.Direccion, E.NIT, E.DepartamentoId, D.Nombre AS DepartamentoNombre, E.IsActive, E.CreatedAt, E.ModifiedAt
    FROM dbo.Empleados E
    INNER JOIN dbo.Departamentos D ON E.DepartamentoId = D.DepartamentoId
    WHERE E.EmpleadoId = @EmpleadoId;
END;
GO
