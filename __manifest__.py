# -*- coding: utf-8 -*-
{
    'name': "Cl Vacaciones/Metas/Sispaco",

    'summary': """
        cl_hldys_gls""",

    'description': """
        cl_hldys_gls
    """,

    'author': "cl_hldys_gls",
    'website': "http://www.yourcompany.com",

    # Categories can be used to filter modules in modules listing
    # Check https://github.com/odoo/odoo/blob/15.0/odoo/addons/base/data/ir_module_category_data.xml
    # for the full list
    'category': 'Uncategorized',
    'version': '0.1',

    # any module necessary for this one to work correctly
    'depends': ['base','hr','claro_oportunidades','claro_campanias'],

    # always loaded
    'data': [
        'security/cl_hldys_gls_security.xml',
        'security/ir.model.access.csv',
        'views/_1_tree.xml',
        'views/_2_form.xml',
        'views/_3_graph.xml',
        'views/_4_pivot.xml',
        'views/_5_search.xml',
        'views/_8_action.xml',
        'views/_9_menu.xml',

    ],
    # only loaded in demonstration mod
    
    'demo': [
        #'demo/demo.xml',
    ],

    'application': True
}
