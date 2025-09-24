
@EndUserText.label: 'Entity for ZTB_EINV_INFO'
//@AbapCatalog.sqlViewName: 'ZV_EINVINFO'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZI_EINV_INFO
  as select from ztb_einv_info
{
    key type as Type,
    key form as Form,
    key serial as Serial,
    description as Description
}
