CLASS zcl_einvoice_builder DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    CLASS-METHODS build_invoice_json
      IMPORTING
                !is_header     TYPE string "zstr_invoice_header
                !it_items      TYPE string "ztab_invoice_items
      RETURNING VALUE(rv_json) TYPE string.
ENDCLASS.



CLASS ZCL_EINVOICE_BUILDER IMPLEMENTATION.


  METHOD build_invoice_json.
    DATA: lv_sum   TYPE p DECIMALS 2 VALUE 0,
          lv_vat   TYPE p DECIMALS 2 VALUE 0,
          lv_total TYPE p DECIMALS 2 VALUE 0.

* DATA: lt_items_json TYPE string_table,
*       lv_items_block TYPE string.
*
* LOOP AT it_items INTO DATA(ls_item).
*   lv_sum   += ls_item-amount.
*   lv_vat   += ls_item-vat.
*   lv_total += ls_item-total.
*
*   DATA(lv_item_json) =   |{{ "line": { ls_item-line }, "code": "{ ls_item-code }", "name": "{ ls_item-name }",|  &&
*                          |"unit": "{ ls_item-unit }", "price": { ls_item-price }, "quantity": { ls_item-quantity },| &&
*                         |"amount": { ls_item-amount }, "vrt": { ls_item-vrt }, "vat": { ls_item-vat }, "total": { ls_item-total } }}|.
*   APPEND lv_item_json TO lt_items_json.
* ENDLOOP.
*
* lv_items_block = |[|.
* LOOP AT lt_items_json INTO DATA(lv_line).
*   IF sy-tabix > 1.
*     lv_items_block = |{ lv_items_block },|.
*   ENDIF.
*   lv_items_block = |{ lv_items_block }{ lv_line }|.
* ENDLOOP.
* lv_items_block = |{ lv_items_block }]|.
*
* rv_json = |{{ "lang": "vi", "inv": {{| &&
*           |"sid": "{ is_header-sid }", "idt": "{ is_header-idt }",| &&
*           |"type": "{ is_header-type }", "form": "{ is_header-form }", "serial": "{ is_header-serial }",| &&
*           |"aun": { is_header-aun }, "paym": "{ is_header-paym }", "curr": "{ is_header-curr }", "exrt": { is_header-exrt },| &&
*           |"bname": "{ is_header-bname }", "btax": "{ is_header-btax }", "baddr": "{ is_header-baddr }",| &&
*           |"bmail": "{ is_header-bmail }", "buyer": "{ is_header-buyer }", "btel": "{ is_header-btel }",| &&
*           |"stax": "{ is_header-stax }", "sign": { is_header-sign }, "sendtype": { is_header-sendtype },| &&
*           |"sendfile": { is_header-sendfile }, "items": { lv_items_block },| &&
*           |"sum": { lv_sum }, "vat": { lv_vat }, "total": { lv_total },| &&
*           |"sumv": { lv_sum }, "vatv": { lv_vat }, "totalv": { lv_total },| &&
*           |"word": "Hai trăm hai mươi nghìn đồng" }} }}|.
  ENDMETHOD.
ENDCLASS.
