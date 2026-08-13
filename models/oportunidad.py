from odoo import api, fields, models, SUPERUSER_ID, _
from datetime import datetime, timedelta, date
from dateutil.relativedelta import relativedelta

class oportunidad(models.Model):
    _inherit = 'claro_oportunidades.oportunidad'

    #SISPACU
    sispaco_check = fields.Boolean(string='Sispaco Check',help="Registro de venta en sispaco",default=False)
    sispaco = fields.Many2one('cl_hldys_gls.sispaco',string='Sispaco')
    