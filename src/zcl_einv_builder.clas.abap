
CLASS zcl_einv_builder DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    types: tt_einv_header TYPE STANDARD TABLE OF zst_einv_header WITH EMPTY KEY,
           tt_einv_item   TYPE STANDARD TABLE OF zst_einv_item   WITH EMPTY KEY.

    class-METHODS build_invoice_json
      IMPORTING
                !it_header     TYPE  tt_einv_header
                !it_items      TYPE  tt_einv_item
      RETURNING VALUE(rv_json) TYPE string.
ENDCLASS.

CLASS zcl_einv_builder IMPLEMENTATION.
  METHOD build_invoice_json.
**********************************************************************
*** Fill data
    DATA: lv_sum   TYPE p DECIMALS 2 VALUE 0,
          lv_vat   TYPE p DECIMALS 2 VALUE 0,
          lv_total TYPE p DECIMALS 2 VALUE 0.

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

    "--------------------------------------------
    " Header payload
    "--------------------------------------------
    TYPES: BEGIN OF ty_inv,
             sid          TYPE string,   " Số hóa đơn
             idt          TYPE string,   " Ngày giờ lập
             type         TYPE string,   " Loại hóa đơn (01GTKT...)
             form         TYPE string,
             serial       TYPE string,
             seq          TYPE string,
             bcode        TYPE string,
             bname        TYPE string,
             baddr        TYPE string,
             btel         TYPE string,
             paym         TYPE string,
             curr         TYPE waers,
             exrt         TYPE decfloat16,
             sumv         TYPE decfloat34,
             sum          TYPE decfloat34,
             vatv         TYPE decfloat34,
             vat          TYPE decfloat34,
             totalv       TYPE decfloat34,
             total        TYPE decfloat34,
             tradeamount  TYPE decfloat34,
             ud           TYPE i,
             discount     TYPE decfloat34,
             aun          TYPE i,
             class        TYPE string,
             type_ref     TYPE i,
             sendtype     TYPE i,
             sendfile     TYPE i,
             adj_only_add TYPE i,
             stax         TYPE string,   " Mã số thuế người bán
             items        TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY,
           END OF ty_inv.

    "--------------------------------------------
    " Root payload
    "--------------------------------------------
    TYPES: BEGIN OF ty_invoice_payload,
             lang TYPE string,
             inv  TYPE ty_inv,
           END OF ty_invoice_payload.
    DATA:ls_payload TYPE ty_invoice_payload.

**********************************************************************
*** Process data

    LOOP AT it_items INTO DATA(ls_item).
      lv_sum   += ls_item-amount.
      lv_vat   += ls_item-vatamount.
      lv_total += ls_item-totalinclvat.
    ENDLOOP.


    "-----------------------------------------------
    " append payload
    "-----------------------------------------------
    ls_payload = VALUE #(
      lang = 'en'
      inv  = VALUE #(
        sid          = '8340000045227'
        idt          = '2025-10-01 03:46:14'
        type         = '01GTKT'
        form         = '1'
        serial       = 'C25TGV'
        seq          = ''
        bcode        = '2711344'
        bname        = 'CÔNG TY TNHH DKSH VIỆT NAM'
        baddr        = '23 ĐƯỜNG ĐỘC LẬP VSIP, THÀNH PHỐ HỒ CHÍ MINH, BÌNH DƯƠNG, ST, VN'
        btel         = '8488125848'
        paym         = 'TM/CK'
        curr         = 'VND'
        exrt         = 1
        sumv         = 2111155
        sum          = 2111155
        vatv         = 168892
        vat          = 168892
        totalv       = 2280047
        total        = 2280047
        tradeamount  = 0
        ud           = 1
        discount     = 0
        aun          = 2
        class        = '0'
        type_ref     = '1'
        sendtype     = 1
        sendfile     = 1
        adj_only_add = 1
        stax         = '0309885615'
        items        = VALUE #(
          ( line     = '000010'
            vrt      = 8
            code     = 'E000033800'
            name     = 'E000033800-PIN ENERGIZER MAX C E93 BP2'
            unit     = 'EA'
            price    = 100555
            quantity = 10
            amount   = 1005550
            vat      = 80444
            total    = 1085994
            pricev   = 100555
            amountv  = 1005550
            vatv     = 80444
            totalv   = 1085994 )
          ( line     = '000020'
            vrt      = 8
            code     = 'E000018000'
            name     = 'E000018000-PIN SẠC ENERGIZER AA 2300MAH NH15ERP2'
            unit     = 'EA'
            price    = 221121
            quantity = 5
            amount   = 1105605
            vat      = 88448
            total    = 1194053
            pricev   = 221121
            amountv  = 1105605
            vatv     = 88448
            totalv   = 1194053 )
        )
      )
    ).

    rv_json = /ui2/cl_json=>serialize(
      data        = ls_payload
      pretty_name = /ui2/cl_json=>pretty_mode-low_case
    ).

  ENDMETHOD.
ENDCLASS.
