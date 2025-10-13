CLASS zcl_einv_logger DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .
    CLASS-METHODS write_log
      IMPORTING
                !iv_companycode    TYPE bukrs
                !iv_fiscalyear     TYPE gjahr
                !iv_documentnumber TYPE char10
                !iv_businessplace  TYPE char4
                !iv_doctype        TYPE char4 OPTIONAL
                !iv_status         TYPE char1 OPTIONAL
                !iv_message        TYPE string OPTIONAL
                !iv_httpcode       TYPE numc3 OPTIONAL
                !iv_apiaction      TYPE char20 OPTIONAL
                !iv_payloadjson    TYPE string OPTIONAL
                !iv_responsejson   TYPE string OPTIONAL
      RAISING   cx_root.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.

CLASS zcl_einv_logger IMPLEMENTATION.

  METHOD write_log.
    TRY.
        DATA(ls_log) = VALUE ztb_einv_logs(
          client         = sy-mandt
          companycode    = iv_companycode
          fiscalyear     = iv_fiscalyear
          documentnumber = iv_documentnumber
          businessplace  = iv_businessplace
          doctype        = iv_doctype
          status         = iv_status
          message        = iv_message
          httpcode       = iv_httpcode
          apiaction      = iv_apiaction
          payloadjson    = iv_payloadjson
          responsejson   = iv_responsejson
          created_at     = sy-uzeit
          created_by     = sy-uname
*  last_changed_at    : abp_lastchange_tstmpl;
*  last_changed_by    : abp_lastchange_user;
        ).

        "Insert log entry
        INSERT ztb_einv_logs FROM @ls_log.
        COMMIT WORK.

      CATCH cx_sy_open_sql_db INTO DATA(lx_db).
        "DB insert error
*        RAISE EXCEPTION NEW cx_root( textid = lx_db->get_text( ) ).
      CATCH cx_root INTO DATA(lx_root).
        RAISE EXCEPTION lx_root.
    ENDTRY.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
  ENDMETHOD.
ENDCLASS.
