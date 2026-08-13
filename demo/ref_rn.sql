WITH
-- 🎯 Configuración global
config AS (
    SELECT '2024-01-01'::date AS fecha_base
),

-- 📆 Generar meses desde la fecha base hasta hoy
meses AS (
    SELECT 
        generate_series(
            date_trunc('month', fecha_base),
            date_trunc('month', CURRENT_DATE),
            interval '1 month'
        )::date AS fecha_mes
    FROM config
),

-- 🚫 Días no laborables
diaLibre AS (
    SELECT 0 AS num, 'Sunday' AS dia
)

SELECT
    to_char(meses.fecha_mes, 'YYYY-MM') AS "Periodo",
    he.name AS "Asesor",
    he.active AS "Activo",
    he.birthday AS "Fecha Ingreso",
    cp.name AS "Depto/CP Claro",
    hd.name AS "Departamento",
    hp.name AS "Estructura Empresarial",
    op.id AS "Id Venta",
    op.campania AS "Campaña (Venta)",
    op.estado_venta AS "Estado Venta",
    op.fecha_ac_inst AS "Fecha Activación",
    op.create_date AS "Fecha Preventa",
    total_series.dias_laborales AS "Días Laborales Mes",
    dias_transcurridos.dias AS "Días Transcurridos",

    -- 📊 Metas AP
    COALESCE(meta1.meta, 0) AS "Meta AP Asignada",
    ROUND(COALESCE(meta1.meta, 0) / NULLIF(total_series.dias_laborales::numeric, 0), 2) AS "Meta AP Diaria",
    ROUND(
        (COALESCE(meta1.meta, 0) / NULLIF(total_series.dias_laborales::numeric, 0)) * dias_transcurridos.dias,
        2
    ) AS "Meta AP Acumulada",

    -- 📊 Metas EQ
    COALESCE(meta2.meta, 0) AS "Meta EQ Asignada",
    ROUND(COALESCE(meta2.meta, 0) / NULLIF(total_series.dias_laborales::numeric, 0), 2) AS "Meta EQ Diaria",
    ROUND(
        (COALESCE(meta2.meta, 0) / NULLIF(total_series.dias_laborales::numeric, 0)) * dias_transcurridos.dias,
        2
    ) AS "Meta EQ Acumulada",

    -- 💰 Ingresos
    SUM(
        CASE 
            WHEN op.tipo_plan != 'EQUIPO' OR op.aum_man = 'MANTIENE' THEN COALESCE(op.valor_plan_aq, 0)
            ELSE 0
        END
    ) AS "Valor Plan Aportado",
    SUM(
        CASE 
            WHEN op.tipo_plan = 'EQUIPO' AND op.aum_man = 'AUMENTA' THEN COALESCE(op.valor_plan_aq, 0)
            ELSE 0
        END
    ) AS "Valor Plan Equipo",
    SUM(
        CASE 
            WHEN op.tipo_plan != 'EQUIPO' OR op.aum_man = 'MANTIENE' THEN COALESCE(op.ingresos_tt, 0)
            ELSE 0
        END
    ) AS "Ingresos Totales Aportado",
    SUM(
        CASE 
            WHEN op.tipo_plan = 'EQUIPO' AND op.aum_man = 'AUMENTA' THEN COALESCE(op.ingresos_tt, 0)
            ELSE 0
        END
    ) AS "Ingresos Totales Equipo"

FROM meses
CROSS JOIN config

-- 👨‍💼 Empleados (he)
LEFT JOIN hr_employee he ON he.active = TRUE

-- 🏢 Departamentos
LEFT JOIN hr_department hd ON he.department_id = hd.id
LEFT JOIN hr_department hp ON hp.id = hd.parent_id
LEFT JOIN claro_campanias_campanias_claro cp ON cp.id = he.campania_cl

-- 🧾 Ventas del asesor en ese mes
LEFT JOIN claro_oportunidades_oportunidad op
    ON op.asesor = he.id
    AND date_trunc('month', op.fecha_ac_inst) = meses.fecha_mes

-- 📈 Metas AP y EQ (una vez por campaña)
LEFT JOIN LATERAL (
    SELECT clmt.meta
    FROM cl_hldys_gls_metas clmt
    WHERE clmt.code = 'RNHMAP' AND clmt.campania_cl = he.campania_cl
    LIMIT 1
) meta1 ON TRUE

LEFT JOIN LATERAL (
    SELECT clmt.meta
    FROM cl_hldys_gls_metas clmt
    WHERE clmt.code = 'RNHMEQ' AND clmt.campania_cl = he.campania_cl
    LIMIT 1
) meta2 ON TRUE

-- 📅 Días laborales del mes
LEFT JOIN LATERAL (
    SELECT COUNT(*) AS dias_laborales
    FROM generate_series(
        meses.fecha_mes,
        (meses.fecha_mes + interval '1 month - 1 day')::date,
        interval '1 day'
    ) diaCalendario
    WHERE 
        trim(to_char(diaCalendario, 'Day')) NOT IN (SELECT dia FROM diaLibre)
        AND EXTRACT(DOW FROM diaCalendario) NOT IN (SELECT num FROM diaLibre)
        AND NOT EXISTS (
            SELECT 1
            FROM cl_hldys_gls_vacaciones chgv
            WHERE diaCalendario BETWEEN chgv.fecha_ini AND chgv.fecha_fin
              AND chgv.activo = TRUE
        )
) total_series ON TRUE

-- 📅 Días transcurridos hasta hoy en ese mes
LEFT JOIN LATERAL (
    SELECT COUNT(*) AS dias
    FROM generate_series(
        meses.fecha_mes,
        LEAST(CURRENT_DATE, (meses.fecha_mes + interval '1 month - 1 day')::date),
        interval '1 day'
    ) diaCalendario
    WHERE 
        trim(to_char(diaCalendario, 'Day')) NOT IN (SELECT dia FROM diaLibre)
        AND EXTRACT(DOW FROM diaCalendario) NOT IN (SELECT num FROM diaLibre)
        AND NOT EXISTS (
            SELECT 1
            FROM cl_hldys_gls_vacaciones chgv
            WHERE diaCalendario BETWEEN chgv.fecha_ini AND chgv.fecha_fin
              AND chgv.activo = TRUE
        )
) dias_transcurridos ON TRUE
GROUP BY
    meses.fecha_mes,
    he.id, he.name, he.active, he.birthday,
    cp.name, hd.name, hp.name,
    op.id, op.campania, op.estado_venta, op.create_date, op.fecha_ac_inst,
    meta1.meta, meta2.meta,
    total_series.dias_laborales, dias_transcurridos.dias
ORDER BY meses.fecha_mes, he.name;
