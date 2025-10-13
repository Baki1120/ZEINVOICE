CLASS zcl_einv_external_api DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    CONSTANTS:
      gc_content_type  TYPE string VALUE 'Content-Type',
      gc_json_content  TYPE string VALUE 'application/json; charset=UTF-8',
      gc_auth_header   TYPE string VALUE 'Authorization',
      gc_bearer_prefix TYPE string VALUE `Bearer `,
      gc_http_ok      TYPE string VALUE '200'.

    CLASS-METHODS: get_signin
        IMPORTING
                  !p_comm_scenario   TYPE if_com_management=>ty_cscn_id
                  !p_service_id      TYPE if_com_management=>ty_cscn_outb_srv_id OPTIONAL
                  !p_comm_system_id  TYPE if_com_management=>ty_cs_id OPTIONAL
        RETURNING VALUE(rv_response) TYPE string
        RAISING   cx_http_dest_provider_error.

    CLASS-METHODS create_invoice
      IMPORTING
        !p_comm_scenario  TYPE if_com_management=>ty_cscn_id
        !p_service_id     TYPE if_com_management=>ty_cscn_outb_srv_id OPTIONAL
        !p_comm_system_id TYPE if_com_management=>ty_cs_id OPTIONAL
        !p_invoice_json   TYPE string
        !p_token          TYPE string
      RETURNING VALUE(rv_response) TYPE string
      RAISING   cx_http_dest_provider_error.

  PRIVATE SECTION.
    CLASS-METHODS:
      create_http_client
        IMPORTING
                  !p_comm_scenario      TYPE if_com_management=>ty_cscn_id
                  !p_service_id         TYPE if_com_management=>ty_cscn_outb_srv_id OPTIONAL
                  !p_comm_system_id     TYPE if_com_management=>ty_cs_id OPTIONAL
        RETURNING VALUE(ro_http_client) TYPE REF TO if_web_http_client
        RAISING   cx_http_dest_provider_error.

    CLASS-METHODS:
      handle_response
        IMPORTING !io_response   TYPE REF TO if_web_http_response
        RETURNING VALUE(rv_text) TYPE string.
ENDCLASS.



CLASS ZCL_EINV_EXTERNAL_API IMPLEMENTATION.


  METHOD get_signin.
    TRY.
        DATA(lo_http_client) = create_http_client(
          p_comm_scenario  = p_comm_scenario
          p_service_id     = p_service_id
          p_comm_system_id = p_comm_system_id
        ).

        DATA(lo_request) = lo_http_client->get_http_request( ).
        lo_request->set_uri_path( |c_signin| ).
        lo_request->set_header_field( i_name = gc_content_type i_value = gc_json_content ).

        DATA(lo_response) = lo_http_client->execute( i_method = if_web_http_client=>post ).

        rv_response = handle_response( lo_response ).

      CATCH cx_http_dest_provider_error INTO DATA(lx_dest_error).
        RAISE EXCEPTION lx_dest_error.

      CATCH cx_web_http_client_error INTO DATA(lx_http_error).
        rv_response = |HTTP Client Error: { lx_http_error->get_text( ) }|.

      CATCH cx_root INTO DATA(lx_root).
        rv_response = |Unexpected Error: { lx_root->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.


  METHOD create_invoice.
    TRY.
        DATA(lo_http_client) = create_http_client(
          p_comm_scenario  = p_comm_scenario
          p_service_id     = p_service_id
          p_comm_system_id = p_comm_system_id
        ).

        DATA(lo_request) = lo_http_client->get_http_request( ).
         lo_request->set_uri_path( 'create-appr-inv' ).
        lo_request->set_header_field( i_name = gc_content_type i_value = gc_json_content ).
        lo_request->set_header_field( i_name = gc_auth_header i_value = |{ gc_bearer_prefix }{ p_token }| ).
        lo_request->set_text( p_invoice_json ).

        DATA(lo_response) = lo_http_client->execute( i_method = if_web_http_client=>post ).
        rv_response = handle_response( lo_response ).

      CATCH cx_http_dest_provider_error INTO DATA(lx_dest_error).
        RAISE EXCEPTION lx_dest_error.

      CATCH cx_web_http_client_error INTO DATA(lx_http_error).
        rv_response = lx_http_error->get_text( ).

      CATCH cx_root INTO DATA(lx_root).
        rv_response = lx_root->get_text( ).
    ENDTRY.
  ENDMETHOD.


  METHOD create_http_client.
    DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
      comm_scenario  = p_comm_scenario
      comm_system_id = p_comm_system_id
      service_id     = p_service_id
    ).

    ro_http_client  = cl_web_http_client_manager=>create_by_http_destination(
      i_destination = lo_destination
    ).
  ENDMETHOD.


  METHOD handle_response.
    DATA(lv_status) = io_response->get_status( ).

    IF lv_status-code = gc_http_ok.
      rv_text = io_response->get_text( ).
    ELSE.
      rv_text = |HTTP Error { lv_status-code }: { io_response->get_text( ) }|.
    ENDIF.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    TRY.
        DATA(lv_result) = zcl_einv_external_api=>get_signin(
          p_comm_scenario  = 'ZCS_INV_SIGNIN'
          p_comm_system_id = 'ZCSYS_INV'
          p_service_id     = 'ZOB_INV_SIGNIN_REST'
        ).

        out->write( lv_result ).

      CATCH cx_root INTO DATA(lx_error).
        out->write( lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
