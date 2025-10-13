CLASS zcl_einv_sd DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_einv_sd IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    SELECT
      b~companycode,
      b~salesorganization,
      b~billingdocument,
      b~billingdocumentdate,
      b~accountingexchangerate,
      b~paymentmethod,
      b~transactioncurrency,
      b~vatregistration,
      totalnetamount,
      totaltaxamount,
      partner~customer
    FROM i_billingdocument AS b
    LEFT JOIN i_billingdocumentpartner AS partner
           ON partner~billingdocument = b~billingdocument
          AND partner~partnerfunction ='RE'
    WHERE b~billingdocumenttype = 'F2'
      AND b~accountingpostingstatus = 'C'
      AND b~billingdocumentiscancelled IS INITIAL
    INTO TABLE @DATA(lt_sd).
    IF sy-subrc = 0.
      "Get Item
      SELECT
        itm~billingdocument,
        salesdocumentitemcategory,
        product,
        billingquantity,
        billingquantityunit,
        conditionrateamount,
        conditionratevalue,
        conditionbasevalue,
        conditiontype,
        subtotal2amount,
        netamount,
        taxamount
      FROM i_billingdocumentitem AS itm
      JOIN @lt_sd AS dt
        ON dt~billingdocument = itm~billingdocument
      LEFT JOIN i_billingdocumentitemprcgelmnt AS itm_prc
             ON itm_prc~billingdocument     = itm~billingdocument
            AND itm_prc~billingdocumentitem = itm~billingdocumentitem
      INTO TABLE @DATA(lt_item).
    ENDIF.

**********************************************************************
    "Get serial
    SELECT
        se~*
    FROM @lt_sd AS dt
    JOIN i_operationalacctgdocitem AS item
      ON item~billingdocument = dt~billingdocument
    JOIN ztb_einv_serial AS se
      ON se~companycode   = dt~companycode
     AND se~businessplace = item~businessplace
    INTO TABLE @DATA(lt_serial).

**********************************************************************
    "process data
    DATA:
*           lt_hdr TYPE TABLE OF zst_einv_header,
*          lt_itm TYPE TABLE OF zst_einv_item,
      ls_hdr TYPE zst_einv_header,
      ls_itm TYPE zst_einv_item.

    DATA: lt_hdr TYPE zcl_einv_builder=>tt_einv_header,
          lt_itm TYPE zcl_einv_builder=>tt_einv_item.
    DATA lv_json TYPE string.

    LOOP AT lt_sd INTO DATA(ls_sd).

      ls_hdr-billingdocument = ls_sd-billingdocument.
      ls_hdr-billingdate     = ls_sd-billingdocumentdate.

      APPEND ls_hdr TO lt_hdr.
      CLEAR ls_hdr.
    ENDLOOP.

**********************************************************************

    "payload input
    lv_json = zcl_einv_builder=>build_invoice_json( it_header = lt_hdr
                                                    it_items  = lt_itm ).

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


**********************************************************************
        "------------------------------------------------------------
        " Organization info (issuer)
        "------------------------------------------------------------
        TYPES: BEGIN OF ty_org,
                 tel_has_taxc               TYPE string,
                 addr_has_taxc              TYPE string,
                 on_has_taxc                TYPE string,
                 on                         TYPE string,
                 ot                         TYPE string,
                 add                        TYPE string,
                 addr                       TYPE string,
                 tel                        TYPE string,
                 mail                       TYPE string,
                 acc                        TYPE string,
                 bank                       TYPE string,
                 sign                       TYPE i,
                 sign_receipt               TYPE i,
                 sign_pitd                  TYPE i,
                 degree_config              TYPE i,
                 receipt_degree_config      TYPE i,
                 taxo                       TYPE string,
                 taxoname                   TYPE string,
                 paxo                       TYPE string,
                 paxoname                   TYPE string,
                 seq                        TYPE i,
                 seq_pitd                   TYPE i,
                 seq_receipt                TYPE i,
                 cfpitd_sign_coordinate     TYPE string,
                 pwd_hard_rule              TYPE i,
                 inv_authorization          TYPE i,
                 use_petro                  TYPE i,
                 use_multiple_ou            TYPE i,
                 use_group_permission       TYPE i,
                 can_rep_adj_wno_inv_logic  TYPE i,
                 using_transform_goods_cate TYPE i,
                 use_fee                    TYPE i,
               END OF ty_org.

        "------------------------------------------------------------
        " Tax info (VAT summary)
        "------------------------------------------------------------
        TYPES: BEGIN OF ty_tax,
                 vrt  TYPE string,
                 vrn  TYPE string,
                 amt  TYPE decfloat34,
                 amtv TYPE decfloat34,
                 vat  TYPE decfloat34,
                 vatv TYPE decfloat34,
               END OF ty_tax.

        "--------------------------------------------
        " Item payload
        "--------------------------------------------
        TYPES: BEGIN OF ty_item,
                 line     TYPE string,
                 vrt      TYPE decfloat16,    " Thuế suất VAT
                 code     TYPE string,        " Mã hàng hóa
                 name     TYPE string,        " Tên hàng hóa
                 unit     TYPE string,        " Đơn vị tính
                 price    TYPE decfloat34,    " Đơn giá
                 quantity TYPE decfloat34,    " Số lượng
                 amount   TYPE decfloat34,    " Thành tiền
                 vat      TYPE decfloat34,    " Tiền thuế VAT
                 total    TYPE decfloat34,    " Tổng cộng
                 pricev   TYPE decfloat34,    " Đơn giá quy đổi
                 amountv  TYPE decfloat34,    " Thành tiền quy đổi
                 vatv     TYPE decfloat34,    " VAT quy đổi
                 totalv   TYPE decfloat34,    " Tổng cộng quy đổi
               END OF ty_item.

        "------------------------------------------------------------
        " Root Structure for eInvoice Response
        "------------------------------------------------------------
        TYPES: BEGIN OF ty_invoice_response,
                 sid                 TYPE string,
                 idt                 TYPE string,
                 type                TYPE string,
                 form                TYPE string,
                 serial              TYPE string,
                 seq                 TYPE string,
                 bcode               TYPE string,
                 bname               TYPE string,
                 baddr               TYPE string,
                 btel                TYPE string,
                 paym                TYPE string,
                 curr                TYPE string,
                 exrt                TYPE decfloat16,
                 sumv                TYPE decfloat34,
                 sum                 TYPE decfloat34,
                 vatv                TYPE decfloat34,
                 vat                 TYPE decfloat34,
                 totalv              TYPE decfloat34,
                 total               TYPE decfloat34,
                 tradeamount         TYPE decfloat34,
                 ud                  TYPE i,
                 aun                 TYPE i,
                 class               TYPE string,
                 type_ref            TYPE i,
                 sendtype            TYPE i,
                 sendfile            TYPE i,
                 adj_only_add        TYPE i,
                 stax                TYPE string,
                 items               TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY,
                 sign                TYPE i,
                 items_special_types TYPE string,
                 org                 TYPE ty_org,
                 hascode             TYPE i,
                 word                TYPE string,
                 name                TYPE string,
                 tax                 TYPE STANDARD TABLE OF ty_tax WITH EMPTY KEY,
                 tradeamountv        TYPE decfloat34,
                 sec                 TYPE string,
                 sname               TYPE string,
                 saddr               TYPE string,
                 smail               TYPE string,
                 stel                TYPE string,
                 taxo                TYPE string,
                 sacc                TYPE string,
                 sbank               TYPE string,
                 ot                  TYPE string,
                 on                  TYPE string,
                 ou                  TYPE i,
                 uc                  TYPE string,
                 id                  TYPE string,
                 status              TYPE i,
                 ic                  TYPE string,
                 adt                 TYPE string,
               END OF ty_invoice_response.

        DATA ls_response TYPE ty_invoice_response .

        /ui2/cl_json=>deserialize(
          EXPORTING
             json             = lv_result
             pretty_name      = /ui2/cl_json=>pretty_mode-camel_case
          CHANGING
            data             = ls_response ).

        out->write( ls_response ).

        TRY.
            "After calling eInvoice API
            zcl_einv_logger=>write_log(
              iv_companycode    = ls_sd-companycode
              iv_fiscalyear     = sy-datum+0(4)
              iv_documentnumber = ls_sd-billingdocument
              iv_businessplace  = ls_sd-companycode
              iv_doctype        = 'INV'
              iv_status         = COND #( WHEN lv_result CS '"status":"success"' THEN 'S' ELSE 'E' )
              iv_message        = lv_result
              iv_apiaction      = 'CREATE_INV'
              iv_payloadjson    = lv_json
              iv_responsejson   = lv_result
            ).

          CATCH cx_root INTO DATA(lx_error).
        ENDTRY.

      CATCH cx_root INTO lx_error.
        out->write( lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
