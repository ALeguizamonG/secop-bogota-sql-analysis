-- ============================================================
-- Pieza 4 - Archivo 02: exploración y clasificación de entidades
-- ============================================================

USE SECOP_Bogota;

-- ------------------------------------------------------------
-- 1. Columnas de la tabla cruda (95 columnas)
-- ------------------------------------------------------------
SELECT ORDINAL_POSITION AS posicion,
       COLUMN_NAME      AS columna
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'SECOP_Raw'
ORDER BY ORDINAL_POSITION;

-- ------------------------------------------------------------
-- 2. ¿Cambian departamento, ciudad, orden y rama?
--    Hallazgos: departamento y orden no cambian (se descartan);
--    ciudad vale 'Bogotá' o 'No Definido' (61.353 contratos sin ciudad);
--    rama sí cambia, pero no es confiable (ver consulta 3).
-- ------------------------------------------------------------
SELECT departamento, ciudad, orden, rama, COUNT(*) AS contratos
FROM SECOP_Raw
GROUP BY departamento, ciudad, orden, rama;

-- ------------------------------------------------------------
-- 3. Entidades de la rama 'Corporación Autónoma'
--    Hallazgo: incluye subredes de salud, la Contraloría y entidades
--    de Cundinamarca -> la columna rama no es confiable.
-- ------------------------------------------------------------
SELECT nombre_entidad, COUNT(*) AS contratos
FROM SECOP_Raw
WHERE rama = 'Corporación Autónoma'
GROUP BY nombre_entidad
ORDER BY contratos DESC;

-- ------------------------------------------------------------
-- 4. Entidades de Cundinamarca que se colaron en el filtro
--    (su sede está en Bogotá y el orden 'Territorial' incluye
--    entidades departamentales)
-- ------------------------------------------------------------
SELECT nombre_entidad, COUNT(*) AS contratos
FROM SECOP_Raw
WHERE nombre_entidad LIKE '%CUNDINAMAR%'
GROUP BY nombre_entidad
ORDER BY contratos DESC;     -- 22 entidades

SELECT COUNT(*) AS contratos
FROM SECOP_Raw
WHERE nombre_entidad LIKE '%CUNDINAMAR%';   -- 8.063 contratos

-- ------------------------------------------------------------
-- 5. Entidades que NO dicen 'Cundinamarca' en el nombre (118)
-- ------------------------------------------------------------
SELECT nombre_entidad, COUNT(*) AS contratos
FROM SECOP_Raw
WHERE nombre_entidad NOT LIKE '%CUNDINAMAR%'
GROUP BY nombre_entidad
ORDER BY contratos DESC;

-- ------------------------------------------------------------
-- 6. Clasificación de las 140 entidades por jurisdicción
--    Reglas automáticas con LIKE + revisión manual de las 37
--    entidades que no encajaban en ninguna regla.
-- ------------------------------------------------------------
SELECT nombre_entidad,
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
       END AS jurisdiccion,
       COUNT(*) AS contratos
FROM SECOP_Raw
GROUP BY nombre_entidad
ORDER BY jurisdiccion, contratos DESC;

-- ------------------------------------------------------------
-- 7. Resumen por jurisdicción (subconsulta) y conciliación
--    Bogotá: 96 entidades, 101.504 contratos (88,1 %)
--    Cundinamarca: 32 entidades, 12.206 contratos (10,6 %)
--    Otra: 12 entidades, 1.552 contratos (1,3 %)
--    Total: 140 entidades, 115.262 contratos (cuadra)
-- ------------------------------------------------------------
SELECT jurisdiccion,
       COUNT(*)       AS entidades,
       SUM(contratos) AS contratos
FROM (
    SELECT nombre_entidad,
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
           END AS jurisdiccion,
           COUNT(*) AS contratos
    FROM SECOP_Raw
    GROUP BY nombre_entidad
) AS t
GROUP BY jurisdiccion;
