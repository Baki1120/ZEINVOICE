CLASS zcl_einvoice_service DEFINITION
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



CLASS ZCL_EINVOICE_SERVICE IMPLEMENTATION.


  METHOD issue_invoice.
    DATA(lv_json) = zcl_einvoice_builder=>build_invoice_json(
      is_header = is_header
      it_items  = it_items
    ).

**********************************************************************
    TRY.
        " Step 1: Get Bearer Token
        DATA(lv_token) = zcl_call_external_api=>get_signin(
          p_comm_scenario  = 'ZCS_INV_SIGNIN'
          p_comm_system_id = 'ZCSYS_INV'
          p_service_id     = 'ZOB_INV_SIGNIN_REST'
        ).

        " Step 2: Call Create Invoice
        rv_result = zcl_call_external_api=>create_invoice(
          p_comm_scenario  = 'ZCS_INV_CREATE'
          p_comm_system_id = 'ZCSYS_INV'
          p_service_id     = 'ZOB_INV_CREATE_REST'
          p_invoice_json   = lv_json
          p_token          = lv_token
        ).

      CATCH cx_root INTO DATA(lx_error).
        rv_result = lx_error->get_text( ).
    ENDTRY.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
TYPES: BEGIN OF ty_taxpayer,
         c0 TYPE string,
         c1 TYPE string,
       END OF ty_taxpayer.

TYPES: BEGIN OF ty_other_info,
         taxpayer       TYPE ty_taxpayer,
         org_pay_income TYPE ty_taxpayer,
       END OF ty_other_info.

TYPES: BEGIN OF ty_pit,
         sid               TYPE string,
         idt               TYPE string,
         type              TYPE string,
         form              TYPE string,
         aun               TYPE i,
         seq               TYPE string,
         bname             TYPE string,
         btax              TYPE string,
         baddr             TYPE string,
         nationality       TYPE string,
         resident          TYPE i,
         idnumber          TYPE string,
         btel              TYPE string,
         bmail             TYPE string,
         bmail_cc          TYPE string,
         bmail_bcc         TYPE string,
         curr              TYPE string,
         exrt              TYPE i,
         income            TYPE string,
         insurance         TYPE i,
         charity_donation  TYPE i,
         month             TYPE i,
         to_month          TYPE i,
         year              TYPE i,
         amt               TYPE i,
         amtv              TYPE i,
         sum               TYPE i,
         sumv              TYPE i,
         vat               TYPE i,
         vatv              TYPE i,
         pit_refund        TYPE i,
         pit_refundv       TYPE i,
         notsendmail       TYPE i,
         sendfile          TYPE i,
         sec               TYPE string,
         other_info        TYPE ty_other_info,
         attach_cfpitd     TYPE string,
         stax              TYPE string,
       END OF ty_pit.

TYPES: BEGIN OF ty_payload,
         lang TYPE string,
         pit  TYPE ty_pit,
       END OF ty_payload.

DATA(ls_payload) = VALUE ty_payload(
  lang = 'vi'
  pit  = VALUE ty_pit(
    sid              = 'test_0809'
    idt              = '2025-09-08 12:00:00'
    type             = '03TNCN'
    form             = '03/TNCN'
    aun              = 2
    seq              = ''
    bname            = 'Nguyen Van A'
    btax             = '2222222222-001'
    baddr            = 'Nam Từ Liêm, Hà Nội'
    nationality      = 'Việt Nam'
    resident         = 0
    idnumber         = '2345678902'
    btel             = '0978526875'
    bmail            = ''
    bmail_cc         = ''
    bmail_bcc        = ''
    curr             = 'VND'
    exrt             = 1
    income           = 'Tháng 1'
    insurance        = 9500
    charity_donation = 5000
    month            = 1
    to_month         = 1
    year             = 2025
    amt              = 10450
    amtv             = 10450
    sum              = 1045
    sumv             = 1045
    vat              = 104
    vatv             = 104
    pit_refund       = 941
    pit_refundv      = 941
    notsendmail      = 0
    sendfile         = 1
    sec              = '1234567893'
    other_info       = VALUE ty_other_info(
                         taxpayer       = VALUE ty_taxpayer( c0 = 'a0' c1 = 'a1' )
                         org_pay_income = VALUE ty_taxpayer( c0 = 'b0' c1 = 'b1' )
                       )
    attach_cfpitd    = '0'
    stax             = '0309885615'
  )
).

DATA(lv_json) = /ui2/cl_json=>serialize(
  data        = ls_payload
  pretty_name = /ui2/cl_json=>pretty_mode-low_case
).

out->write( lv_json ) .
**********************************************************************


    TRY.
        " Step 1: Get Bearer Token
        DATA(lv_token) = zcl_call_external_api=>get_signin(
          p_comm_scenario  = 'ZCS_INV_SIGNIN'
          p_comm_system_id = 'ZCSYS_INV'
          p_service_id     = 'ZOB_INV_SIGNIN_REST'
        ).

        " Step 2: Call Create Invoice
        DATA(lv_result) = zcl_call_external_api=>create_invoice(
          p_comm_scenario  = 'ZCS_INV_SIGNIN'
          p_comm_system_id = 'ZCSYS_INV'
          p_service_id     = 'ZOB_INV_SIGNIN_REST'
          p_invoice_json   = lv_json
          p_token          = lv_token
        ).
        out->write( lv_result ).

      CATCH cx_root INTO DATA(lx_error).
        out->write( lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
