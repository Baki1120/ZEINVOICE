CLASS zcl_einv_call_service DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CLASS-METHODS issue_invoice
      IMPORTING
                !is_header       TYPE string "zstr_invoice_header
                !it_items        TYPE string "ztab_invoice_items
      RETURNING VALUE(rv_result) TYPE string.
ENDCLASS.



CLASS ZCL_EINV_CALL_SERVICE IMPLEMENTATION.


  METHOD issue_invoice.

*    DATA(lv_json) = zcl_einv_builder=>build_invoice_json(
*      is_header = is_header
*      it_items  = it_items
*    ).

**********************************************************************
*    TRY.
*        " Step 1: Get Bearer Token
*        DATA(lv_token) = zcl_einv_external_api=>get_signin(
*          p_comm_scenario  = 'ZCS_INV_SIGNIN'
*          p_comm_system_id = 'ZCSYS_INV'
*          p_service_id     = 'ZOB_INV_SIGNIN_REST'
*        ).
*
*        " Step 2: Call Create Invoice
*        rv_result = zcl_einv_external_api=>create_invoice(
*          p_comm_scenario  = 'ZCS_INV_CREATE'
*          p_comm_system_id = 'ZCSYS_INV'
*          p_service_id     = 'ZOB_INV_CREATE_REST'
*          p_invoice_json   = lv_json
*          p_token          = lv_token
*        ).
*
*      CATCH cx_root INTO DATA(lx_error).
*        rv_result = lx_error->get_text( ).
*    ENDTRY.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.

    " Header invoice
    TYPES: BEGIN OF ty_inv,
             type     TYPE string,
             form     TYPE string,
             serial   TYPE string,
             seq      TYPE string,
             idt      TYPE d,          " Invoice date
             sid      TYPE string,     " Invoice number
             paym     TYPE string,     " Payment method
             curr     TYPE waers,      " Currency
             exrt     TYPE string,     " Exchange rate
             aun      TYPE string,
             class    TYPE string,
             type_ref TYPE string,
             stax     TYPE string,     " Seller tax code
             bcode    TYPE string,
             bname    TYPE string,     " Buyer name
             btax     TYPE string,     " Buyer tax code
             baddr    TYPE string,     " Buyer address
           END OF ty_inv.

    " Line item
    TYPES: BEGIN OF ty_item,
             line        TYPE string,
             type        TYPE string,
             code        TYPE string,
             name        TYPE string,
             unit        TYPE string,
             price       TYPE string,
             quantity    TYPE string,
             vrt         TYPE string,     " VAT rate
             perdiscount TYPE string,
             amtdiscount TYPE string,
             amount      TYPE string,
             vat         TYPE string,
             total       TYPE string,
           END OF ty_item.

    TYPES: tt_item TYPE STANDARD TABLE OF ty_item WITH DEFAULT KEY.

    " Payload tổng thể
    TYPES: BEGIN OF ty_invoice_payload,
             lang   TYPE string,
             inv    TYPE ty_inv,
             items  TYPE tt_item,
             sum    TYPE string,
             vat    TYPE string,
             total  TYPE string,
             sumv   TYPE string,
             vatv   TYPE string,
             totalv TYPE string,
           END OF ty_invoice_payload.

    DATA(ls_payload) = VALUE ty_invoice_payload(
      lang = 'vi'
      inv  = VALUE ty_inv(
                type        = '01GTKT'
                form        = '1'
                serial      = 'C25TGV'
                seq         = ''
                idt         = '2025-10-01'
                sid         = '0090000126'
                paym        = 'TM'
                curr        = 'VND'
                exrt        = '1'
                aun         = '2'
                class       = '0'
                type_ref    = '1'
                stax        = '0309885615'
                bcode       = '1011'
                bname       = 'CÔNG TY TNHH SHOPEE'
                btax        = '1234567890'
                baddr       = '29 đường Liễu Giai, Phường Ngọc Khánh, Quận Ba Đình, Hà Nội'
             )
      items = VALUE tt_item(
                ( line        = '1'
                  type        = 'SP'
                  code        = '10000001'
                  name        = 'Stölzle Kaiser Ly Bia Có Quai CC 300ml'
                  unit        = 'ST'
                  price       = '55000'
                  quantity    = '1'
                  vrt         = '10'
                  perdiscount = ''
                  amtdiscount = ''
                  amount      = '55000'
                  vat         = '5500'
                  total       = '60500'
                )
             )
      sum    = '55000'
      vat    = '5500'
      total  = '60500'
      sumv   = '55000'
      vatv   = '5500'
      totalv = '60500'
    ).


    DATA(lv_json) = /ui2/cl_json=>serialize(
      data        = ls_payload
      pretty_name = /ui2/cl_json=>pretty_mode-low_case
    ).

    out->write( lv_json ) .
**********************************************************************
    TRY.
        " Step 1: Get Bearer Token
        DATA(lv_token) = zcl_einv_external_api=>get_signin(
          p_comm_scenario  = 'ZCS_EINV'
          p_comm_system_id = 'ZCSYS_EINV'
          p_service_id     = 'ZOB_EINV_REST'
        ).

        " Step 2: Call Create Invoice
        DATA(lv_result) = zcl_einv_external_api=>create_invoice(
          p_comm_scenario  = 'ZCS_EINV'
          p_comm_system_id = 'ZCSYS_EINV'
          p_service_id     = 'ZOB_EINV_REST'
          p_invoice_json   = lv_json
          p_token          = lv_token
        ).
        out->write( lv_result ).

      CATCH cx_root INTO DATA(lx_error).
        out->write( lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
