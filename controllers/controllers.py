from odoo import http,_
from odoo.http import content_disposition, dispatch_rpc, request, serialize_exception as _serialize_exception



class ClaroCCInforme(http.Controller):
     @http.route('/claro/cc/informe', auth="public")
     def index(self, id=None, **kw):
       

       return 'Hello, Claro World      ddddddddddd!'

class ClaroCCBinary(http.Controller):

    @http.route(['/claroccweb/content',
        '/claroccweb/content/<string:xmlid>',
        '/claroccweb/content/<string:xmlid>/<string:filename>',
        '/claroccweb/content/<int:id>',
        '/claroccweb/content/<int:id>/<string:filename>',
        '/claroccweb/content/<string:model>/<int:id>/<string:field>',
        '/claroccweb/content/<string:model>/<int:id>/<string:field>/<string:filename>'], type='http', auth="public")
    def content_common(self, xmlid=None, model='ir.attachment', id=None, field='datas',
                       filename=None, filename_field='name', unique=None, mimetype=None,
                       download=None, data=None, token=None, access_token=None, **kw):

        file_bin = request.env['ir.http']._get_content_common(xmlid=xmlid, model=model, res_id=id, field=field, unique=unique, filename=filename,
            filename_field=filename_field, download=download, mimetype=mimetype, access_token=access_token, token=token)
        

        try:
            r = request.env[model].browse(int(id))
            r.write({'adjunto':False})
        except Exception as e:
            print(e)

        return file_bin