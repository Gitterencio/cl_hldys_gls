from odoo import api, fields, models, SUPERUSER_ID, _
from openerp.exceptions import UserError, ValidationError


class Vacaciones(models.Model):
    _name = 'cl_hldys_gls.vacaciones'
    _description = 'CL VACACIONES'
    #_order = ''

    fecha_ini = fields.Date(string='Fecha Inicio',default=fields.date.today(), required=True) 
    fecha_fin = fields.Date(string='Fecha Fin',default=fields.date.today(), required=True) 
    activo = fields.Boolean(string="Activo",help="Activo",default=True)



    """
    SELECT *
FROM rango_fechas
WHERE DATE '2025-03-12' BETWEEN fecha_ini AND fecha_fin;


SELECT EXISTS (
  SELECT 1
  FROM rango_fechas
  WHERE '2025-03-12' BETWEEN fecha_ini AND fecha_fin
) AS esta_en_rango;


    
    """