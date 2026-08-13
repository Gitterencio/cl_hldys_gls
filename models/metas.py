from odoo import api, fields, models, SUPERUSER_ID, _
from openerp.exceptions import UserError, ValidationError

class Metas(models.Model):
    _name = 'cl_hldys_gls.metas'
    _description = 'CL METAS'

    campania_cl = fields.Many2one('claro_campanias.campanias_claro',string='Campaña')
    code = fields.Char('Codigo',required=True)
    meta = fields.Float("Meta",(8,2),required=True)

    @api.constrains('code')
    def _check_cod_unique(self):
        cod = self.env['cl_hldys_gls.metas'].search([('campania_cl', '=', self.campania_cl),('code', '=', self.code)])
        if len(cod) > 1:
            raise ValidationError("YA EXISTE UN REGISTRO CON ESTE CODIGO")
        
    def name_get(self):
        resultados=[]
        for reporte in self:
            descripcion = f'{reporte.code}_{reporte.campania_cl.name}'
            resultados.append((reporte.id,descripcion))
        return resultados