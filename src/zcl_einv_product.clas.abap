CLASS zcl_einv_product DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .
  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun.
    TYPES: BEGIN OF ty_input,
             product        TYPE string,
             iv_description TYPE string,
           END OF ty_input.
    TYPES: BEGIN OF ty_output,
             iv_description TYPE string,
           END OF ty_output.

    DATA: lt_product     TYPE TABLE OF ty_input,
          lt_description TYPE TABLE OF ty_output.

    METHODS get_product_description
      IMPORTING lang       TYPE string
      CHANGING  lt_product LIKE lt_product.

  PROTECTED SECTION.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_product_data,
             product  TYPE string,
             language TYPE string,
             longtext TYPE string,
           END OF ty_product_data.
    TYPES: tt_product_data TYPE STANDARD TABLE OF ty_product_data WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_json_d,
             results TYPE tt_product_data,
           END OF ty_json_d.

    TYPES: BEGIN OF ty_json_response,
             d TYPE ty_json_d,
           END OF ty_json_response.
ENDCLASS.



CLASS ZCL_EINV_PRODUCT IMPLEMENTATION.


  METHOD get_product_description.
    DATA: base_url             TYPE string,
          path                 TYPE string,
          entity               TYPE string,
          filter_str           TYPE string,
          url_full             TYPE string,
          authorization_header TYPE string,
          response             TYPE string,
          parsed_response      TYPE ty_json_response,
          lt_res               TYPE tt_product_data.

    " --- Build filter string from lt_product ---
    LOOP AT lt_product INTO DATA(ls_prod).
      IF filter_str IS INITIAL.
        filter_str = |Product eq '{ ls_prod-product }'|.
      ELSE.
        filter_str = |{ filter_str } or Product eq '{ ls_prod-product }'|.
      ENDIF.
    ENDLOOP.

    TRY.
        base_url = cl_abap_context_info=>get_system_url( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    path     = '/sap/opu/odata/sap/API_PRODUCT_SRV'.
    entity   = 'A_ProductBasicText'.
    url_full = |{ base_url }{ path }/{ entity }?$filter={ filter_str } and Language eq '{ lang }'|.

    TRY.
        DATA(dest) = cl_http_destination_provider=>create_by_url( url_full ).
        DATA(client) = cl_web_http_client_manager=>create_by_http_destination( dest ).
      CATCH cx_static_check.
        RETURN.
    ENDTRY.

    authorization_header = 'RUlWX0JUUDpCVFB1c2VyZm9yQlRQYXBpdGVzdEAxMjM='.
    DATA(req) = client->get_http_request( ).
    req->set_header_field( i_name = 'Authorization' i_value = |Basic { authorization_header }| ).
    req->set_header_field( i_name = 'Accept'        i_value = 'application/json' ).

    TRY.
        response = client->execute( if_web_http_client=>get )->get_text( ).
      CATCH cx_web_http_client_error cx_web_message_error.
        RETURN.
    ENDTRY.

    TRY.
        /ui2/cl_json=>deserialize(
          EXPORTING json = response
          CHANGING  data = parsed_response
        ).
      CATCH cx_root INTO DATA(exc).
        RETURN.
    ENDTRY.

    "result API
    lt_res = parsed_response-d-results.

    " --- Return lt_product ---
    LOOP AT lt_product ASSIGNING FIELD-SYMBOL(<ls_prod>).
      READ TABLE lt_res INTO DATA(ls_res)
        WITH KEY product = <ls_prod>-product.
      IF sy-subrc = 0.
        <ls_prod>-iv_description = ls_res-longtext.
      ENDIF.
    ENDLOOP.

    TRY.
        client->close( ).
      CATCH cx_web_http_client_error.
    ENDTRY.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    " Main method, can be used for testing
    DATA: lt_product TYPE TABLE OF ty_input.

    DATA(lo_prod) = NEW zcl_einv_product( ).
    lo_prod->get_product_description( EXPORTING lang = 'EN'
                                      CHANGING  lt_product = lt_product ).

  ENDMETHOD.
ENDCLASS.
