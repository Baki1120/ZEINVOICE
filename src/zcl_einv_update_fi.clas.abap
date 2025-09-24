CLASS zcl_einv_update_fi DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_EINV_UPDATE_FI IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: lt_je  TYPE TABLE FOR ACTION IMPORT i_journalentrytp~change,
          lv_cid TYPE abp_behv_cid.

    TRY.
        lv_cid = to_upper( cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ) ).
      CATCH cx_uuid_error.
        ASSERT 1 = 0.
    ENDTRY.
    APPEND INITIAL LINE TO lt_je ASSIGNING FIELD-SYMBOL(<je>).

* Header Control
    DATA ls_header_control LIKE <je>-%param-%control.
    ls_header_control-documentheadertext = if_abap_behv=>mk-on.
    ls_header_control-documentreferenceid = if_abap_behv=>mk-on.

* GL Item Control
    DATA lt_glitem LIKE <je>-%param-_glitems.
    DATA ls_glitem LIKE LINE OF lt_glitem.
    DATA ls_glitem_control LIKE ls_glitem-%control.
    ls_glitem_control-glaccountlineitem = if_abap_behv=>mk-on.
    ls_glitem_control-documentitemtext = if_abap_behv=>mk-on.
    ls_glitem_control-assignmentreference = if_abap_behv=>mk-on.
    ls_glitem_control-statecentralbankpaymentreason = if_abap_behv=>mk-on.
    ls_glitem_control-supplyingcountry = if_abap_behv=>mk-on.

* APAR Item Control
    DATA lt_aparitem LIKE <je>-%param-_aparitems.
    DATA ls_aparitem LIKE LINE OF lt_aparitem.
    DATA ls_aparitem_control LIKE ls_aparitem-%control.
    ls_aparitem_control-glaccountlineitem = if_abap_behv=>mk-on.
    ls_aparitem_control-documentitemtext = if_abap_behv=>mk-on.
    ls_aparitem_control-assignmentreference = if_abap_behv=>mk-on.
    ls_aparitem_control-specialglaccountassignment = if_abap_behv=>mk-on.


* Test Data
    <je>-accountingdocument = '4900000000' .
    <je>-fiscalyear = '2025'.
    <je>-companycode = '1010'.
    <je>-%param = VALUE #(
     documentheadertext  = 'TEST by 17092025'
     documentreferenceid = 'DEBK1DEAC121004'
     %control = ls_header_control
*     _glitems = VALUE #( ( glaccountlineitem = '000002'
*     documentitemtext = 'GL Item test 1400000959-2'
*     assignmentreference = '20210204'
*     statecentralbankpaymentreason = '017'
*     supplyingcountry = 'CN'
*     %control = ls_glitem_control )
*     )
*     _aparitems = VALUE #( (
*     glaccountlineitem = '000001'
*     documentitemtext = 'APAR Item te0959-4'
*     assignmentreference = '20210204'
*     specialglaccountassignment = '123'
*     %control = ls_aparitem_control )
*     )
     ) .
    MODIFY ENTITIES OF i_journalentrytp
     ENTITY journalentry
     EXECUTE change FROM lt_je
     FAILED DATA(ls_failed_deep)
     REPORTED DATA(ls_reported_deep)
     MAPPED DATA(ls_mapped_deep).

    IF ls_failed_deep IS NOT INITIAL.
      ROLLBACK ENTITIES.
      LOOP AT ls_reported_deep-journalentry ASSIGNING FIELD-SYMBOL(<ls_reported_deep>).
        DATA(lv_result) = <ls_reported_deep>-%msg->if_message~get_text( ).
        out->write( lv_result ).
      ENDLOOP.
    ELSE.
      COMMIT ENTITIES BEGIN
      RESPONSE OF i_journalentrytp
      FAILED DATA(lt_commit_failed)
      REPORTED DATA(lt_commit_reported).
      COMMIT ENTITIES END.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
