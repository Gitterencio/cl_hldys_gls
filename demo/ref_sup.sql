WITH
-- 🧩 Configuración base
config AS (
    SELECT '2024-01-01'::date AS fecha_base
),

-- 💤 Días no laborables (solo domingo por ahora)
diaLibre AS (
    SELECT 0 AS num, 'Sunday' AS dia
),

-- 🗓️ Generar meses desde la fecha base hasta el mes actual
serie_meses AS (
    SELECT generate_series(
        date_trunc('month', (SELECT fecha_base FROM config)),
        date_trunc('month', NOW()::date),
        interval '1 month'
    )::date AS mes
)

SELECT
    -- 📆 Datos de días laborales y transcurridos
    total_series.dias_laborales AS "Dias Laborales Mes",
    dias_transcurridos.dias AS "Dias Transcurridos",

    -- 🎯 Metas
    COALESCE(meta1.meta, 0) AS "Meta1 Asignada",
    ROUND(COALESCE(meta1.meta, 0) / NULLIF(total_series.dias_laborales::numeric, 0), 2) AS "Meta1 Diaria",
    ROUND(
        (COALESCE(meta1.meta, 0) / NULLIF(total_series.dias_laborales::numeric, 0)) * dias_transcurridos.dias,
        2
    ) AS "Meta1 Acumulada",

    -- 👤 Datos del asesor
    he.name AS "Asesor",
    he.active AS "Activo",
    he.birthday AS "Fecha Ingreso",
    COALESCE(he.birthday, config.fecha_base) AS "Fecha Base Usada",

    -- 🏢 Estructura organizacional
    hd.name AS "Departamento",
    hp.name AS "Estructura Empresarial",
    cp.name AS "Depto/CP Claro",

    -- 📅 Periodo
    sm.mes AS "Fecha Inicio Periodo",
    DATE_PART('year', AGE(sm.mes, COALESCE(he.birthday, config.fecha_base))) * 12 +
    DATE_PART('month', AGE(sm.mes, COALESCE(he.birthday, config.fecha_base))) AS "Anti. Meses",
    CONCAT('Mes ',
           DATE_PART('year', AGE(sm.mes, COALESCE(he.birthday, config.fecha_base))) * 12 +
           DATE_PART('month', AGE(sm.mes, COALESCE(he.birthday, config.fecha_base))) + 1
    ) AS "Antigüedad",

    -- 💼 Oportunidad / Venta
    (CASE WHEN op.id IS NOT NULL THEN 1 ELSE 0 END) AS "Tiene Venta",
    COALESCE(op.id, 0) AS "Id Venta",
    COALESCE(op.campania, '') AS "Campaña (Venta)",
    COALESCE(op.estado_venta, 'sin_venta') AS "Estado Venta",
    COALESCE(op.fecha_ac_inst, sm.mes) AS "Fecha Activacion",
    TO_CHAR(sm.mes, 'YYYY-MM') AS "Mes Activacion",
    op.create_date AS "Fecha Preventa",
    COALESCE(op.valor_plan_aq, 0) AS "Valor del plan",
    COALESCE(op.ingresos_tt, 0) AS "Ingresos Totales"

FROM
    hr_employee he
    CROSS JOIN config
    CROSS JOIN serie_meses sm

    -- 🧾 Oportunidades/Ventas
    LEFT JOIN claro_oportunidades_oportunidad op 
        ON op.asesor = he.id
        AND date_trunc('month', op.fecha_ac_inst) = sm.mes

    -- 🧭 Departamentos
    LEFT JOIN hr_department hd ON he.department_id = hd.id
    LEFT JOIN hr_department hp ON hp.id = hd.parent_id

    -- 📈 Meta lateral
    LEFT JOIN LATERAL (
        SELECT clmt.meta, clmt.campania_cl
        FROM cl_hldys_gls_metas clmt
        WHERE clmt.code = op.campania
        LIMIT 1
    ) meta1 ON TRUE

    LEFT JOIN claro_campanias_campanias_claro cp ON cp.id = meta1.campania_cl

    -- 📅 Cálculo de días laborales del mes
    CROSS JOIN LATERAL (
        SELECT COUNT(*) AS dias_laborales
        FROM generate_series(sm.mes, sm.mes + INTERVAL '1 month' - INTERVAL '1 day', interval '1 day') AS d
        WHERE
            trim(to_char(d, 'Day')) NOT IN (SELECT dia FROM diaLibre)
            AND EXTRACT(DOW FROM d) NOT IN (SELECT num FROM diaLibre)
            AND NOT EXISTS (
                SELECT 1 FROM cl_hldys_gls_vacaciones v
                WHERE d BETWEEN v.fecha_ini AND v.fecha_fin AND v.activo = TRUE
            )
    ) total_series

    -- 📅 Cálculo de días transcurridos del mes actual
    CROSS JOIN LATERAL (
        SELECT COUNT(*) AS dias
        FROM generate_series(sm.mes, LEAST(NOW()::date, sm.mes + INTERVAL '1 month' - INTERVAL '1 day'), interval '1 day') AS d
        WHERE
            trim(to_char(d, 'Day')) NOT IN (SELECT dia FROM diaLibre)
            AND EXTRACT(DOW FROM d) NOT IN (SELECT num FROM diaLibre)
            AND NOT EXISTS (
                SELECT 1 FROM cl_hldys_gls_vacaciones v
                WHERE d BETWEEN v.fecha_ini AND v.fecha_fin AND v.activo = TRUE
            )
    ) dias_transcurridos

ORDER BY sm.mes ASC;
