USE SECOP_Bogota;

SELECT MONTH(fecha_de_firma) AS numero_del_mes,
	COUNT(*) AS cantidad_de_contratos,
	SUM(valor_del_contrato) AS valor_total_contratado,
	AVG(valor_del_contrato) AS promedio_contratado
FROM Contratos
WHERE jurisdiccion = 'Bogotá'
GROUP BY MONTH(fecha_de_firma)
ORDER BY MONTH(fecha_de_firma)


USE SECOP_Bogota;

SELECT modalidad_de_contratacion,
	COUNT(*) AS cantidad_de_contratos,
	SUM(valor_del_contrato) AS valor_total_contratado,
	AVG(valor_del_contrato) AS promedio_contratado
FROM Contratos
WHERE jurisdiccion = 'Bogotá'
GROUP BY modalidad_de_contratacion
ORDER BY valor_total_contratado DESC


USE SECOP_Bogota;

SELECT 
	COUNT(*) AS cantidad_de_contratos,
	SUM(valor_del_contrato) AS valor_total_contratado,
	AVG(valor_del_contrato) AS promedio_contratado,
	SUM(valor_del_contrato) * 100.0 / SUM(SUM(valor_del_contrato)) OVER () AS porcentaje_valor,
	COUNT(*) * 100.0 / SUM(COUNT(valor_del_contrato)) OVER () AS porcentaje_contratos,
	CASE
		WHEN modalidad_de_contratacion LIKE '%Licitación%' OR modalidad_de_contratacion LIKE '%Selecci%' 
		OR modalidad_de_contratacion LIKE '%Mínima%' OR modalidad_de_contratacion LIKE '%mérito%' THEN 'Con competencia'
		WHEN modalidad_de_contratacion LIKE '%directa%' THEN 'Sin competencia'
		WHEN modalidad_de_contratacion LIKE '%especial%' THEN 'Régimen especial'
		ELSE 'Revisar'
	END AS clasificacion
FROM Contratos
WHERE jurisdiccion = 'Bogotá'
GROUP BY 	
	CASE
		WHEN modalidad_de_contratacion LIKE '%Licitación%' OR modalidad_de_contratacion LIKE '%Selecci%' 
		OR modalidad_de_contratacion LIKE '%Mínima%' OR modalidad_de_contratacion LIKE '%mérito%' THEN 'Con competencia'
		WHEN modalidad_de_contratacion LIKE '%directa%' THEN 'Sin competencia'
		WHEN modalidad_de_contratacion LIKE '%especial%' THEN 'Régimen especial'
		ELSE 'Revisar'
	END 
ORDER BY valor_total_contratado DESC


USE SECOP_Bogota;

SELECT 
	modalidad_de_contratacion,
	COUNT(*) AS cantidad_de_contratos
FROM Contratos
WHERE jurisdiccion = 'Bogotá'	
	AND CASE
		WHEN modalidad_de_contratacion LIKE '%Licitación%' OR modalidad_de_contratacion LIKE '%Selección%' 
		OR modalidad_de_contratacion LIKE '%Mínima%' THEN 'Con competencia'
		WHEN modalidad_de_contratacion LIKE '%directa%' THEN 'Sin competencia'
		WHEN modalidad_de_contratacion LIKE '%especial%' THEN 'Régimen especial'
		ELSE 'Revisar'
	END = 'Revisar'
GROUP BY modalidad_de_contratacion

/* El grupo de con competencia representa el 2,8% de la cantidad de contratos, pero eso contrasta con el 33,7% del valor contratado lo que significa que fueron pocos contratos pero grandes. Esto se debe a que, para contratos grandes, la competencia es obligatoria. El otro 66% corresponde a los grupos Sin competencia (44,3 %) y Régimen especial (22 %). Con respecto a este último regimen especial, este se lleva el 31% de los contratos, es mucho para ser especial, quedaría por responder, ¿cuáles entidades exactamente corresponden a este régimen? También corresponden a un 22,0% del valor total contratado, todavía sigue siendo grande */

USE SECOP_Bogota;

SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Contratos';

-- Pregunta 2: duración de los contratos

USE SECOP_Bogota;

SELECT 
	AVG(DATEDIFF(DAY, fecha_de_inicio_del_contrato, fecha_de_fin_del_contrato)) AS duracion_promedio,
	MIN(DATEDIFF(DAY, fecha_de_inicio_del_contrato, fecha_de_fin_del_contrato)) AS duracion_minima,
	MAX(DATEDIFF(DAY, fecha_de_inicio_del_contrato, fecha_de_fin_del_contrato)) AS duracion_maxima
FROM Contratos
WHERE jurisdiccion = 'Bogotá' AND DATEDIFF(DAY, fecha_de_inicio_del_contrato, fecha_de_fin_del_contrato) >= 0

USE SECOP_Bogota;

SELECT 
	COUNT(*) AS contratos_duracion_negativa
FROM Contratos
WHERE DATEDIFF(DAY, fecha_de_inicio_del_contrato, fecha_de_fin_del_contrato) < 0 AND jurisdiccion = 'Bogotá'

USE SECOP_Bogota;

SELECT 
	COUNT(*) AS contratos_fecha_nula
FROM Contratos
WHERE (fecha_de_inicio_del_contrato IS NULL OR fecha_de_fin_del_contrato IS NULL) AND jurisdiccion = 'Bogotá'

/* 1. 271 días de promedio indica que, en promedio, los contratos tienen duración menor a una vigencia fiscal.
2. La mayoría de los contratos no duran un año porque muchos de ellos son contratos a personal con una duración menor a un año, como se hacen por prestación de servicios y la mayoría empiezan en enero y febrero, la duración suele abarcar todo el año fiscal
3. Me parece raro que hayan contratos que duren 0 días, qué representa eso? Que se hicieron sólo para una actividad que pueda durar el mismo día, como si fuera un trabajo corto. Comparado con el de mayor duración que dura un poco más de 16 años*/

USE SECOP_Bogota;

SELECT DISTINCT
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY DATEDIFF(DAY, fecha_de_inicio_del_contrato, fecha_de_fin_del_contrato)) OVER () AS duracion_mediana
FROM Contratos
WHERE jurisdiccion = 'Bogotá' AND DATEDIFF(DAY, fecha_de_inicio_del_contrato, fecha_de_fin_del_contrato) >= 0

/* Significa que los contratos largos y los cortos están proporcionales, o sea, no hay una proporción muy grande entre ambos contratos de gran duración y de pequeña duración,
Bueno, los contratos que yo firmaba en hacienda eran de una duración máxima de 5 meses, así que no estoy seguro de esa parte */

USE SECOP_Bogota;

SELECT TOP 20
	id_contrato, 
	valor_del_contrato,
	NTILE(100) OVER (ORDER BY valor_del_contrato DESC) AS percentil
FROM Contratos
WHERE jurisdiccion = 'Bogotá'
ORDER BY valor_del_contrato DESC


USE SECOP_Bogota;

WITH contratos_rankeados AS (
    SELECT
        id_contrato,
        valor_del_contrato,
        NTILE(100) OVER (ORDER BY valor_del_contrato DESC) AS percentil,
		CASE
			WHEN modalidad_de_contratacion LIKE '%Licitación%' OR modalidad_de_contratacion LIKE '%Selecci%' 
			OR modalidad_de_contratacion LIKE '%Mínima%' OR modalidad_de_contratacion LIKE '%mérito%' THEN 'Con competencia'
			WHEN modalidad_de_contratacion LIKE '%directa%' THEN 'Sin competencia'
			WHEN modalidad_de_contratacion LIKE '%especial%' THEN 'Régimen especial'
			ELSE 'Revisar'
	END AS clasificacion

    FROM Contratos
    WHERE jurisdiccion = 'Bogotá'
)
SELECT 
	clasificacion,
	COUNT(*) AS contratos,
	SUM(valor_del_contrato) AS valor,
	SUM(valor_del_contrato) * 100.0 / SUM(SUM(valor_del_contrato)) OVER () AS porcentaje_valor
FROM contratos_rankeados
WHERE percentil = 1
GROUP BY clasificacion

/* Hallazgo pregunta 3: concentración del valor
   El 1 % de los contratos (1.016) concentra el 66,1 % del valor contratado en Bogotá (11,02 billones),
   unas 66 veces lo que le correspondería con un reparto parejo.
   Dentro de ese top 1 %, solo el 45,6 % del valor pasó por competencia: el 54,4 % (unos 6 billones)
   corresponde a contratación directa (283 contratos, unos 13.800 millones en promedio) y a régimen especial (244).
   Significado: revisando unos 1.000 contratos se cubren dos tercios del dinero; ahí debe enfocarse la vigilancia.
   Pregunta abierta: ¿qué entidades firmaron los contratos directos más grandes? ¿Son convenios entre entidades públicas? */


USE SECOP_Bogota;

SELECT 
	COUNT(*) AS total_contratos,
	SUM(CASE WHEN fecha_de_fin_del_contrato > '2025-12-31' THEN 1 ELSE 0 END) AS contratos_cruzan,
	SUM(CASE WHEN fecha_de_fin_del_contrato > '2025-12-31' THEN 1 ELSE 0 END)*100.0/COUNT(*) AS porcentaje_cruzan
FROM Contratos
WHERE jurisdiccion = 'Bogotá'

/* Hallazgo: cruce de vigencia
   El 51,4 % de los contratos firmados en 2025 (52.176) termina después del 31 de diciembre de 2025.
   Como la duración mediana es de 272 días, no se debe a contratos largos, sino a contratos
   firmados después del primer trimestre que terminan en la vigencia siguiente.
   Implicación: buena parte del presupuesto 2026 llega comprometido desde 2025.
   Pregunta abierta: ¿estos contratos se respaldan con vigencias futuras o terminan como reservas presupuestales? */

USE SECOP_Bogota;

SELECT
	COUNT(*) AS total_contratos,
	SUM(CASE WHEN dias_adicionados > 0 THEN 1 ELSE 0 END) AS contratos_con_adicion,
	SUM(CASE WHEN dias_adicionados > 0 THEN 1 ELSE 0 END)*100.0/COUNT(*) AS porcentaje_con_adicion,
	AVG(CASE WHEN dias_adicionados > 0 THEN dias_adicionados END) AS promedio_dias_adicionados
FROM Contratos
WHERE jurisdiccion = 'Bogotá'


USE SECOP_Bogota;

SELECT
	CASE
		WHEN fecha_de_fin_del_contrato > '2025-12-31' THEN 'Cruza'
		ELSE 'No cruza'
	END AS grupo,
	COUNT(*) AS total_contratos,
	SUM(CASE WHEN dias_adicionados > 0 THEN 1 ELSE 0 END) AS con_prorroga,
	SUM(CASE WHEN dias_adicionados > 0 THEN 1 ELSE 0 END)*100.0/COUNT(*) AS porcentaje_con_prorroga
FROM Contratos
WHERE jurisdiccion = 'Bogotá' AND fecha_de_fin_del_contrato IS NOT NULL
GROUP BY CASE
		WHEN fecha_de_fin_del_contrato > '2025-12-31' THEN 'Cruza'
		ELSE 'No cruza'
	END

/* Hallazgo: prórrogas y cruce de vigencia
   El 50,6 % de los contratos tuvo prórroga, con 77 días adicionados en promedio (unos 28 % más que la duración mediana).
   De los contratos que cruzan la vigencia, el 74,5 % tuvo prórroga, frente al 25,2 % de los que no la cruzan:
   casi 3 veces más. Esto respalda con fuerza la hipótesis de que las prórrogas extienden los contratos a la vigencia siguiente.
   Limitación: no tenemos la fecha de fin original (antes de la prórroga), así que no se puede afirmar causalidad.
   Preguntas abiertas: ¿cuántos contratos habrían terminado en 2025 sin prórroga? ¿Cuál es la prórroga máxima de los que no cruzan? */


   /* =====================================================================
   CONCLUSIONES - PIEZA 4: CONTRATACIÓN PÚBLICA DE BOGOTÁ (SECOP II, 2025)
   =====================================================================

   1. CONTEXTO
   Analicé los contratos de SECOP II firmados en 2025 por entidades con sede en Bogotá.
   La información inicial tenía una tabla de 95 columnas, de las que elegí 17 relevantes, e
   incluía entidades departamentales y de otras categorías. Clasifiqué las entidades por
   jurisdicción con CASE: de 115.262 contratos, quedaron 101.504 de entidades de Bogotá.

   2. HALLAZGOS
   - Meses: el 37 % de los contratos se firma en enero y febrero. Posiblemente se firman al
     inicio de la vigencia para que duren la mayor parte del año.
   - Competencia: los contratos con competencia son el 2,8 % de los contratos, pero el 33,7 %
     del valor. Su promedio es de unos 1.976 millones, unas 18 veces el de la contratación directa.
   - Top 1 %: 1.016 contratos concentran el 66,1 % del valor total. Dentro de ese grupo, solo el
     45,6 % del valor pasó por competencia, frente al 33,7 % en el total: la competencia aumenta
     en los contratos grandes (unos 12 puntos porcentuales), pero no llega a ser mayoría.
   - Cruce de vigencia: el 51,4 % de los contratos termina después del 31 de diciembre de 2025.
     Como la duración mediana es de 272 días, no se debe a contratos largos.
   - Prórrogas: el 50,6 % de los contratos tuvo prórroga, con 77 días adicionados en promedio.
     De los contratos que cruzan la vigencia, el 74,5 % tuvo prórroga, frente al 25,2 % de los
     que no la cruzan. La prórroga puede provocar el cruce, pero no necesariamente es la única razón.

   3. LIMITACIONES
   - No se conoce la fecha de fin original antes de la prórroga, lo que habría permitido
     aclarar la relación entre prórrogas y cruce de vigencia.
   - Los nombres de las modalidades de contratación no están estandarizados.

   4. RECOMENDACIONES
   a) Calidad de datos: SECOP no presenta un campo confiable que indique el orden territorial
      de cada entidad; tuve que construir mi propia columna con CASE. Incluir ese campo
      facilitaría el análisis por entidad territorial.
   b) Control: enfocar la revisión en el top 1 % de los contratos por valor. Así se pasa de
      revisar 101.504 contratos a solo 1.016, y aun así se cubre el 66 % del dinero contratado.
      Para priorizar todavía más, se puede empezar por los 527 contratos de ese grupo que no
      pasaron por competencia abierta, que suman cerca de 6 billones.
   ===================================================================== */
