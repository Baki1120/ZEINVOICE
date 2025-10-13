@EndUserText.label: 'Einv: Table Mapping Serial'
@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
define view entity ZI_EinvTableMappingSer
  as select from ZTB_EINV_SERIAL
  association to parent ZI_EinvTableMappingSer_S as _EinvTableMappingAll on $projection.SingletonID = _EinvTableMappingAll.SingletonID
{
  key COMPANYCODE as Companycode,
  key BUSINESSPLACE as Businessplace,
  VATNO as Vatno,
  SALESORG as Salesorg,
  TYPE as Type,
  FORM as Form,
  SERIAL as Serial,
  VALIDFROM as Validfrom,
  @Semantics.systemDateTime.createdAt: true
  CREATED_AT as CreatedAt,
  @Semantics.user.createdBy: true
  CREATED_BY as CreatedBy,
  @Semantics.systemDateTime.lastChangedAt: true
  LAST_CHANGED_AT as LastChangedAt,
  @Semantics.user.lastChangedBy: true
  LAST_CHANGED_BY as LastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  @Consumption.hidden: true
  LOCAL_LAST_CHANGED_AT as LocalLastChangedAt,
  @Consumption.hidden: true
  1 as SingletonID,
  _EinvTableMappingAll
}
