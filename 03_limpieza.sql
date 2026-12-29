-- ============================================================
-- Pieza 4 - Archivo 03: limpieza y creación de la tabla Contratos
-- ============================================================

USE SECOP_Bogota;

-- ------------------------------------------------------------
-- 1. Vista previa del formato de fechas y valores
--    Fechas en ISO 8601 (2025-10-08T12:12:17.479); las horas de
--    inicio y fin son valores de relleno -> se convierten a DATE.
--    Valores enteros, pero se usa DECIMAL(18,2) por seguridad.
-- ------------------------------------------------------------
SELECT TOP 10
       id_contrato,
       fecha_de_firma,
       fecha_de_inicio_del_contrato,
       fecha_de_fin_del_contrato,
       valor_del_contrato,
       valor_pagado,
       dias_adicionados
FROM SECOP_Raw;

-- ------------------------------------------------------------
-- 2. Prueba de conversión: valores que no se pueden convertir
--    Resultado: 0 fallas en las 6 columnas (100 % convertibles)
-- ------------------------------------------------------------
SELECT COUNT(*) AS total,
       SUM(CASE WHEN fecha_de_firma IS NOT NULL
                 AND TRY_CONVERT(DATE, LEFT(fecha_de_firma, 10)) IS NULL
                THEN 1 ELSE 0 END) AS fallas_fecha_firma,
       SUM(CASE WHEN fecha_de_inicio_del_contrato IS NOT NULL
                 AND TRY_CONVERT(DATE, LEFT(fecha_de_inicio_del_contrato, 10)) IS NULL
                THEN 1 ELSE 0 END) AS fallas_fecha_inicio,
       SUM(CASE WHEN fecha_de_fin_del_contrato IS NOT NULL
                 AND TRY_CONVERT(DATE, LEFT(fecha_de_fin_del_contrato, 10)) IS NULL
                THEN 1 ELSE 0 END) AS fallas_fecha_fin,
       SUM(CASE WHEN valor_del_contrato IS NOT NULL
                 AND TRY_CONVERT(DECIMAL(18,2), valor_del_contrato) IS NULL
                THEN 1 ELSE 0 END) AS fallas_valor_contrato,
       SUM(CASE WHEN valor_pagado IS NOT NULL
                 AND TRY_CONVERT(DECIMAL(18,2), valor_pagado) IS NULL
                THEN 1 ELSE 0 END) AS fallas_valor_pagado,
       SUM(CASE WHEN dias_adicionados IS NOT NULL
                 AND TRY_CONVERT(INT, dias_adicionados) IS NULL
                THEN 1 ELSE 0 END) AS fallas_dias_adicionados
FROM SECOP_Raw;

-- ------------------------------------------------------------
-- 3. Creación de la tabla limpia Contratos
--    17 columnas de análisis + jurisdiccion. Se excluye 'rama'
--    (no confiable). Resultado: 115.262 filas.
-- ------------------------------------------------------------
DROP TABLE IF EXISTS Contratos;

SELECT id_contrato,
       nombre_entidad,
       sector,
       proveedor_adjudicado,
       documento_proveedor,
       tipodocproveedor,
       tipo_de_contrato,
       objeto_del_contrato,
       modalidad_de_contratacion,
       justificacion_modalidad_de,
       estado_contrato,
       TRY_CONVERT(DATE, LEFT(fecha_de_firma, 10))               AS fecha_de_firma,
       TRY_CONVERT(DATE, LEFT(fecha_de_inicio_del_contrato, 10)) AS fecha_de_inicio_del_contrato,
       TRY_CONVERT(DATE, LEFT(fecha_de_fin_del_contrato, 10))    AS fecha_de_fin_del_contrato,
       TRY_CONVERT(DECIMAL(18,2), valor_del_contrato)            AS valor_del_contrato,
       TRY_CONVERT(DECIMAL(18,2), valor_pagado)                  AS valor_pagado,
       TRY_CONVERT(INT, dias_adicionados)                        AS dias_adicionados,
       CASE
           WHEN nombre_entidad LIKE '%CUNDINAMAR%'
             OR nombre_entidad LIKE '%IDACO%'
             OR nombre_entidad LIKE '%IDECUT%'
             OR nombre_entidad LIKE '%EFR SAS%'
             OR nombre_entidad LIKE '%IPYBAC%'
             OR nombre_entidad LIKE '%CERCANIA AL CIUDADANO%'
             OR nombre_entidad LIKE '%CONTEMPORANEA%'
             OR nombre_entidad LIKE '%PROSPECTIVA%'
             OR nombre_entidad LIKE '%SECRETARÍA DE VIVIENDA%'
             OR nombre_entidad LIKE '%ACODER%'
             OR nombre_entidad LIKE '%SAMARITANA%'            THEN 'Cundinamarca'
           WHEN nombre_entidad LIKE '%PARQUES NACIONALES%'
             OR nombre_entidad LIKE '%RAPE%'
             OR nombre_entidad LIKE '%RAP-LLANOS%'
             OR nombre_entidad LIKE '%REGIÓN METROPOLITANA%'
             OR nombre_entidad LIKE '%CASA DEL VALLE%'
             OR nombre_entidad LIKE '%ASOCAPITALES%'
             OR nombre_entidad LIKE '%AGENCIA REGIONAL DE MOVILIDAD%'
             OR nombre_entidad LIKE '%ASEGURAMIENTO EN SALUD%'
             OR nombre_entidad LIKE '%CENAC%'
             OR nombre_entidad LIKE '%AUTORIDADES TRADICIONALES%'
             OR nombre_entidad LIKE '%FEDERACION NACIONAL%'
             OR nombre_entidad LIKE '%GESTION ADMINISTRATIVA Y TECNICA%' THEN 'Otra'
           WHEN nombre_entidad LIKE '%DISTRIT%'
             OR nombre_entidad LIKE '%BOGOT%'
             OR nombre_entidad LIKE '%SUBRED%'
             OR nombre_entidad LIKE '%LOCAL%'
             OR nombre_entidad LIKE '%I.E.D%'
             OR nombre_entidad LIKE '%IED%'                   THEN 'Bogotá'
           ELSE 'Bogotá'   -- el resto se revisó manualmente: son entidades distritales
       END AS jurisdiccion
INTO Contratos
FROM SECOP_Raw;

-- ------------------------------------------------------------
-- 4. Verificación de la tabla limpia (debe cuadrar con el resumen)
-- ------------------------------------------------------------
SELECT jurisdiccion, COUNT(*) AS contratos
FROM Contratos
GROUP BY jurisdiccion;
