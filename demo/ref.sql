WITH
-- 🎯 Variable global de configuración
config AS (
    SELECT '2022-01-01'::date AS fecha_base
),

diaLibre AS (
    SELECT 0 AS "num", 'Sunday' AS "dia"
)

SELECT 
    total_series.dias_laborales AS "Dias Laborales Mes",
    dias_transcurridos.dias AS "Dias Transcurridos",
    he.name AS "Asesor",
    he.active AS "Activo",
    he.birthday AS "Fecha Ingreso",
    (COALESCE(he.birthday, config.fecha_base) + MAKE_INTERVAL(months => contAntig."Anti. Meses"::INTEGER))::date AS "Fecha Inicio Periodo",
    contAntig."Anti. Meses",
    CONCAT('Mes ', "Anti. Meses" + 1) AS "Antigüedad",
    hd.name AS "Departamento", 
    hp.name AS "Estructura Empresarial",
    op.campania  AS "Campaña(Venta)",
    op.estado_venta  AS "Estado Venta",
    op.fecha_ac_inst  AS "Fecha Activacion",
    op.create_date  AS "Fecha Preventa",
    op.valor_plan_aq AS "Valor del plan",
    op.ingresos_tt AS "Ingresos Totales",
    COALESCE(he.birthday, config.fecha_base) AS "Fecha Base Usada"

FROM claro_oportunidades_oportunidad op
INNER JOIN hr_employee he  ON op.asesor = he.id
LEFT JOIN hr_department hd ON he.department_id = hd.id 
LEFT JOIN hr_department hp ON hp.id = hd.parent_id
CROSS JOIN config  -- 👈 así la variable está disponible en todo el query

CROSS JOIN LATERAL (
    SELECT 
        CASE 
            WHEN op.fecha_ac_inst < COALESCE(he.birthday, config.fecha_base) THEN
                ((DATE_PART('year', AGE(op.fecha_ac_inst, COALESCE(he.birthday, config.fecha_base))) * 12) + 
                DATE_PART('month', AGE(op.fecha_ac_inst, COALESCE(he.birthday, config.fecha_base)))) - 1
            ELSE
                ((DATE_PART('year', AGE(op.fecha_ac_inst, COALESCE(he.birthday, config.fecha_base))) * 12) + 
                DATE_PART('month', AGE(op.fecha_ac_inst, COALESCE(he.birthday, config.fecha_base))))
        END AS "Anti. Meses"
) contAntig

CROSS JOIN LATERAL (
    SELECT 
        COUNT(*) AS dias_laborales
    FROM generate_series(
            (COALESCE(he.birthday, config.fecha_base) + MAKE_INTERVAL(months => contAntig."Anti. Meses"::INTEGER))::date,
            (COALESCE(he.birthday, config.fecha_base) + MAKE_INTERVAL(months => contAntig."Anti. Meses"::INTEGER + 1) - MAKE_INTERVAL(days => 1))::date,
            INTERVAL '1 day'
        ) AS diaCalendario
    WHERE 
        (trim(to_char(diaCalendario, 'Day')) NOT IN (SELECT dia FROM diaLibre)
        AND EXTRACT(DOW FROM diaCalendario) NOT IN (SELECT num FROM diaLibre))
        AND NOT EXISTS (
            SELECT 1
            FROM cl_hldys_gls_vacaciones chgv
            WHERE diaCalendario BETWEEN chgv.fecha_ini AND chgv.fecha_fin
              AND chgv.activo = TRUE
        )
) AS total_series

CROSS JOIN LATERAL (
    SELECT 
        CASE
            WHEN NOW()::date <= (COALESCE(he.birthday, config.fecha_base) + MAKE_INTERVAL(months => contAntig."Anti. Meses"::INTEGER + 1) - MAKE_INTERVAL(days => 1))::date
            THEN (
                SELECT COUNT(*)
                FROM generate_series(
                    (COALESCE(he.birthday, config.fecha_base) + MAKE_INTERVAL(months => contAntig."Anti. Meses"::INTEGER))::date,
                    NOW()::date,
                    INTERVAL '1 day'
                ) AS diaCalendario
                WHERE 
                    (trim(to_char(diaCalendario, 'Day')) NOT IN (SELECT dia FROM diaLibre)
                    AND EXTRACT(DOW FROM diaCalendario) NOT IN (SELECT num FROM diaLibre))
                    AND NOT EXISTS (
                        SELECT 1
                        FROM cl_hldys_gls_vacaciones chgv
                        WHERE diaCalendario BETWEEN chgv.fecha_ini AND chgv.fecha_fin
                          AND chgv.activo = TRUE
                    )
            )
            ELSE total_series.dias_laborales
        END AS dias
) AS dias_transcurridos

--WHERE op.estado_venta = 'activa_instalada' 
--AND op.fecha_ac_inst IS NOT NULL
ORDER BY contAntig."Anti. Meses" ASC;
