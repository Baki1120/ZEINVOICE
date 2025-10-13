CLASS zcl_einv_login DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CLASS-METHODS create_client
      IMPORTING
        url           TYPE string
      RETURNING
        VALUE(result) TYPE REF TO if_web_http_client
      RAISING
        cx_web_http_client_error
        cx_web_message_error
        cx_static_check.

    CLASS-METHODS get_einv_login_api
      RETURNING VALUE(result) TYPE string
      RAISING   cx_web_http_client_error
                cx_web_message_error
                cx_static_check.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_EINV_LOGIN IMPLEMENTATION.


  METHOD create_client.
    DATA(dest) = cl_http_destination_provider=>create_by_url( url ).
    result = cl_web_http_client_manager=>create_by_http_destination( dest ).
  ENDMETHOD.


  METHOD get_einv_login_api .
    DATA: lv_user TYPE string VALUE 'DEV_COMM_USER',
          lv_pwd  TYPE string VALUE 'ife%JJqN&z+Lrs9sJ7izPtX6k9H[oG4tBLDpddg$'.

    DATA(lv_hostname) = cl_abap_context_info=>get_system_url( ).

    DATA(lv_url) = |https://{ lv_hostname(8) }-api.s4hana.cloud.sap/sap/opu/odata/sap/YY1_EINV_LOGIN_CDS/YY1_EINV_LOGIN|.

    DATA(client) = create_client( lv_url ).

    DATA(req) = client->get_http_request( ).
    req->set_authorization_basic(
      i_username = lv_user
      i_password = lv_pwd
    ).
    req->set_header_field( i_name = 'Accept' i_value = 'application/json' ).

    TRY.
        result = client->execute( if_web_http_client=>get )->get_text( ).
      CATCH cx_web_http_client_error cx_web_message_error.
    ENDTRY.

**********************************************************************
    " Define local types for JSON
    TYPES: BEGIN OF ty_result,
             companycode     TYPE string,
             businessplace   TYPE string,
             username        TYPE string,
             password        TYPE string,
             account         TYPE string,
             accountpassword TYPE string,
             link            TYPE string,
           END OF ty_result.
    TYPES: tt_result TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY.
    TYPES: BEGIN OF ty_d,
             results TYPE tt_result,
           END OF ty_d.
    TYPES: BEGIN OF ty_root,
             d TYPE ty_d,
           END OF ty_root.

    DATA(ls_root) = VALUE ty_root( ).

    /ui2/cl_json=>deserialize(
      EXPORTING
        json        = result
        pretty_name = /ui2/cl_json=>pretty_mode-camel_case
      CHANGING
        data        = ls_root
    ).

**********************************************************************
    "Append data
    DATA ls_einv_login TYPE ztb_einv_login.
    LOOP AT ls_root-d-results INTO DATA(ls_row).
      ls_einv_login-client        = sy-mandt.
      ls_einv_login-companycode   = ls_row-companycode.
      ls_einv_login-businessplace = ls_row-businessplace.
      ls_einv_login-username      = ls_row-username.
      ls_einv_login-password      = ls_row-password.
      ls_einv_login-account       = ls_row-account.
      ls_einv_login-accountpass   = ls_row-accountpassword.
      ls_einv_login-linkinterface = ls_row-link.

      "Check if record already exists based on key
      SELECT SINGLE *
        FROM ztb_einv_login
        WHERE companycode   = @ls_einv_login-companycode
          AND businessplace = @ls_einv_login-businessplace
          AND username      = @ls_einv_login-username
        INTO @DATA(ls_exist).

      IF sy-subrc = 0.
        "record exists → update
        UPDATE ztb_einv_login FROM @ls_einv_login.
        commit work.
      ELSE.
        "record not found → insert
        INSERT ztb_einv_login FROM @ls_einv_login.
        commit work.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.
ENDCLASS.
