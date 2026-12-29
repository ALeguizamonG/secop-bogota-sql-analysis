-- ============================================================
-- Pieza 4: SECOP II - Contratos de entidades territoriales con sede en Bogotá, 2025
-- Archivo 01: carga y verificación de los datos
-- Fuente: datos.gov.co, SECOP II - Contratos Electrónicos (jbjy-vk9h)
-- Filtro de descarga: departamento = 'Distrito Capital de Bogotá',
--                     orden = 'Territorial', fecha de firma en 2025
-- Carga: asistente "Importar archivo plano" de SSMS, todas las columnas
--        como NVARCHAR(MAX) en la tabla cruda SECOP_Raw
-- ============================================================

USE SECOP_Bogota;

-- Verificación: el portal reporta 115.262 contratos con este filtro
SELECT COUNT(*) AS total_contratos
FROM SECOP_Raw;   -- Resultado: 115262 (cuadra con la fuente)
