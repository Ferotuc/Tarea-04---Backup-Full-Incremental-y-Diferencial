USE tracking;
GO

SELECT TOP 20 * 
FROM Clientes;
GO

SELECT TOP 20 * 
FROM Envios;
GO



SELECT TOP 20 * 
FROM Historial_Tracking
ORDER BY id_historial;
GO


USE tracking;
GO

SELECT *
FROM Envios
WHERE numero_guia = 'TRK000000001';
GO



USE tracking;
GO

BACKUP DATABASE tracking
TO DISK = 'C:\Backup\tracking_full.bak'
WITH FORMAT, INIT, NAME = 'Backup completo de tracking';
GO

--bb
USE tracking;
GO

DELETE FROM Historial_Tracking;
DELETE FROM Envios;
DELETE FROM Clientes;
GO

USE tracking;
GO

DROP TABLE Historial_Tracking;
DROP TABLE Envios;
DROP TABLE Clientes;
GO


--verificat

USE tracking;
GO

SELECT *
FROM Envios
WHERE numero_guia = 'TRK000000001';
GO

--recuc
USE master;
GO

ALTER DATABASE tracking
SET SINGLE_USER
WITH ROLLBACK IMMEDIATE;
GO

RESTORE DATABASE tracking
FROM DISK = 'C:\Backup\tracking_full.bak'
WITH REPLACE;
GO

ALTER DATABASE tracking
SET MULTI_USER;
GO

--probar2

USE tracking;
GO

SELECT COUNT(*) AS total_clientes FROM Clientes;
SELECT COUNT(*) AS total_envios FROM Envios;
SELECT COUNT(*) AS total_historial FROM Historial_Tracking;
GO



USE master;
GO

ALTER DATABASE tracking SET RECOVERY FULL;
GO


--dia1
BACKUP DATABASE tracking
TO DISK = 'C:\BackupTracking\tracking_full_dia1.bak'
WITH FORMAT, INIT, NAME = 'Backup Full Día 1 - tracking';
GO


--cambios

USE tracking;
GO

INSERT INTO Clientes (nombre, apellido, telefono, direccion, email)
VALUES 
('Carlos', 'Lopez', '55551111', 'Zona 1, Guatemala', 'carlos@correo.com'),
('Ana', 'Perez', '55552222', 'Zona 10, Guatemala', 'ana@correo.com');
GO

INSERT INTO Envios (numero_guia, id_cliente, destinatario, direccion_destino, peso_kg, fecha_creacion, estado_actual)
VALUES
('TRK900000001', 1001, 'Luis Gomez', 'Zona 5, Guatemala', 2.50, CAST(GETDATE() AS DATE), 'Bodega'),
('TRK900000002', 1002, 'Maria Ruiz', 'Zona 7, Guatemala', 1.75, CAST(GETDATE() AS DATE), 'Enviado');
GO

INSERT INTO Historial_Tracking (id_envio, estado, ubicacion, fecha_hora, observacion)
VALUES
(500001, 'Ruta', 'Unidad de reparto', GETDATE(), 'Cambio manual para prueba');
GO

--bakupdia1

BACKUP DATABASE tracking
TO DISK = 'C:\BackupTracking\tracking_diff_dia1.bak'
WITH DIFFERENTIAL, INIT, NAME = 'Backup Diferencial Día 1 - tracking';
GO



USE tracking;
GO

UPDATE Envios
SET estado_actual = 'Ruta'
WHERE numero_guia = 'TRK900000001';
GO

INSERT INTO Historial_Tracking (id_envio, estado, ubicacion, fecha_hora, observacion)
SELECT id_envio, 'Ruta', 'Unidad de reparto', GETDATE(), 'Paquete en ruta'
FROM Envios
WHERE numero_guia = 'TRK900000001';
GO



BACKUP LOG tracking
TO DISK = 'C:\BackupTracking\tracking_log_dia1.trn'
WITH INIT, NAME = 'Backup Log Día 1 - tracking';
GO



--dia2
USE tracking;
GO

INSERT INTO Envios (numero_guia, id_cliente, destinatario, direccion_destino, peso_kg, fecha_creacion, estado_actual)
VALUES
('TRK900000003', 1001, 'Jose Martinez', 'Zona 11, Guatemala', 3.20, CAST(GETDATE() AS DATE), 'Bodega');
GO

INSERT INTO Historial_Tracking (id_envio, estado, ubicacion, fecha_hora, observacion)
SELECT id_envio, 'Bodega', 'Bodega Central', GETDATE(), 'Paquete recibido'
FROM Envios
WHERE numero_guia = 'TRK900000003';
GO


--bakupdia2

BACKUP DATABASE tracking
TO DISK = 'C:\BackupTracking\tracking_diff_dia2.bak'
WITH DIFFERENTIAL, INIT, NAME = 'Backup Diferencial Día 2 - tracking';
GO



USE tracking;
GO

UPDATE Envios
SET estado_actual = 'Entregado'
WHERE numero_guia = 'TRK900000002';
GO

INSERT INTO Historial_Tracking (id_envio, estado, ubicacion, fecha_hora, observacion)
SELECT id_envio, 'Entregado', 'Dirección del destinatario', GETDATE(), 'Entregado correctamente'
FROM Envios
WHERE numero_guia = 'TRK900000002';
GO



BACKUP LOG tracking
TO DISK = 'C:\BackupTracking\tracking_log_dia2.trn'
WITH INIT, NAME = 'Backup Log Día 2 - tracking';
GO




--dias1 y 2

SELECT  
    database_name,
    backup_start_date,
    backup_finish_date,
    type,
    physical_device_name
FROM msdb.dbo.backupset bs
INNER JOIN msdb.dbo.backupmediafamily bmf
    ON bs.media_set_id = bmf.media_set_id
WHERE database_name = 'tracking'
ORDER BY backup_finish_date DESC;
GO
