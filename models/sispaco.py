from odoo import api, fields, models, SUPERUSER_ID, _
from openerp.exceptions import UserError, ValidationError


class Sispaco(models.Model):
    _name = 'cl_hldys_gls.sispaco'
    _description = 'CL SISPACO'
    _order='start_date desc'

    description = fields.Char('Desc. Corta',required=True)
    start_date = fields.Date(string='Inicio Periodo',required=True)
    end_date = fields.Date(string='Fin Periodo',required=True)
    sispaco_check = fields.Boolean(string='Sispaco Check',help="Revisaso",default=False)
    file = fields.Binary(string='Archivo')
    file_name = fields.Char(string='Nombre Archivo')

    def name_get(self):
        resultados=[]
        for reporte in self:
            descripcion = f'{reporte.description}//({reporte.start_date}-{reporte.end_date})'
            resultados.append((reporte.id,descripcion))
        return resultados
    
    
    