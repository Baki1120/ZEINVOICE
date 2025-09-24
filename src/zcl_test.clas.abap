CLASS zcl_test DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun.

    CLASS-DATA: lv_error TYPE string.
    CLASS-METHODS create_client
      IMPORTING url           TYPE string
      RETURNING VALUE(result) TYPE REF TO if_web_http_client
      RAISING   cx_static_check.

    CLASS-METHODS get_einv_info_cbo
      IMPORTING salesdocument TYPE string
                identifier    TYPE string
      RETURNING VALUE(result) TYPE string.

    CLASS-METHODS usr_data
      RETURNING VALUE(usr_pd) TYPE string  .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TEST IMPLEMENTATION.


  METHOD create_client.
    DATA(dest) = cl_http_destination_provider=>create_by_url( url ).
    result = cl_web_http_client_manager=>create_by_http_destination( dest ).
  ENDMETHOD.


method  get_einv_info_cbo.

ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    DATA url             TYPE string.
    DATA client_id       TYPE string.
    DATA client_password TYPE string.
    DATA result TYPE string.

    TRY.
        DATA(lv_hostname) = cl_abap_context_info=>get_system_url( ).
      CATCH cx_static_check.
        lv_error = 'Error'.
    ENDTRY.
    IF 0 = 1.
    ENDIF.
    "Data(host) = lv_hostname(8).
*    IF identifier = 'C'.
*      url = |https://{ lv_hostname(8) }-api.s4hana.cloud.sap:443/sap/opu/odata/sap/API_CREDIT_MEMO_REQUEST_SRV/A_CreditMemoReqText(CreditMemoRequest='{ salesdocument }',Language='EN',LongTextID='ZS02')?$format=json|.
*    ELSEIF identifier = 'D'.
      url = |https://{ lv_hostname(8) }-api.s4hana.cloud.sap/sap/opu/odata/sap/YY1_INVOICEINFORMATION_CDS/YY1_INVOICEINFORMATION|.
*    ENDIF.
    TRY.
        DATA(client) = create_client( url ).
      CATCH cx_static_check.
        lv_error = 'Error'.
    ENDTRY.

    DATA(i_pwd) = usr_data( ).
    DATA(req) = client->get_http_request( ).
    req->set_authorization_basic(
    i_username = 'DEV_COMM_USER'
    i_password = i_pwd )  .

    req->set_header_field( i_name = 'Accept' i_value = 'application/json' ).

    TRY.
        DATA(url_response) = client->execute( if_web_http_client=>get )->get_text( ).
      CATCH cx_web_http_client_error cx_web_message_error.
        lv_error = 'Error'.
    ENDTRY.
    DATA(result2) = url_response .

**********************************************************************
TYPES: BEGIN OF ty_metadata,
         id   TYPE string,
         uri  TYPE string,
         type TYPE string,
       END OF ty_metadata.

TYPES: BEGIN OF ty_deferred,
         uri TYPE string,
       END OF ty_deferred.

TYPES: BEGIN OF ty_rel,
         __deferred TYPE ty_deferred,
       END OF ty_rel.

TYPES: BEGIN OF ty_result,
         __metadata                    TYPE ty_metadata,
         sap_uuid                        TYPE string,
         sap_createddatetime             TYPE string,
         sap_createdbyuser               TYPE string,
         sap_createdbyuser_text          TYPE string,
         sap_lastchangeddatetime         TYPE string,
         sap_lastchangedbyuser           TYPE string,
         sap_lastchangedbyuser_text      TYPE string,
         type                            TYPE string,
         form                            TYPE string,
         serial                          TYPE string,
         to_sapsysadmindatachangeuser    TYPE ty_rel,
         to_sapsysadmindatacreateuser    TYPE ty_rel,
       END OF ty_result.

TYPES: tt_result TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY.

TYPES: BEGIN OF ty_d,
         results TYPE tt_result,
       END OF ty_d.

TYPES: BEGIN OF ty_root,
         d TYPE ty_d,
       END OF ty_root.


DATA: lv_json TYPE string,    " chứa JSON trả về
      ls_root TYPE ty_root.

" Parse JSON
        /ui2/cl_json=>deserialize(
          EXPORTING
            json        = result2
            pretty_name = /ui2/cl_json=>pretty_mode-camel_case
          CHANGING
            data        = ls_root ).

DATA ls_einv TYPE ztb_einv_info.
LOOP AT ls_root-d-results INTO DATA(ls_row).
  ls_einv-client      = sy-mandt.
  ls_einv-type        = ls_row-type.
  ls_einv-form        = ls_row-form.
  ls_einv-serial      = ls_row-serial.
  ls_einv-description = 'JSONLOAD'.   " hoặc map trường khác nếu có

  INSERT ztb_einv_info FROM @ls_einv.

ENDLOOP.

  ENDMETHOD.


  METHOD usr_data.
    CONSTANTS i_pd TYPE string VALUE '7V#}#{TwdHe$kxE)e5)2PBt{Ja8Pr@AkmfEcuRK7'.
    usr_pd = i_pd.
    CONDENSE usr_pd.
  ENDMETHOD.
ENDCLASS.
