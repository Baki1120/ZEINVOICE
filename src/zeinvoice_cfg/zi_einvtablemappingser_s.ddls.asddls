@EndUserText.label: 'Einv: Table Mapping Serial Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.semanticKey: [ 'SingletonID' ]
@UI: {
  headerInfo: {
    typeName: 'EinvTableMappingAll'
  }
}
define root view entity ZI_EinvTableMappingSer_S
  as select from I_Language
    left outer join ZTB_EINV_SERIAL on 0 = 0
  association [0..*] to I_ABAPTransportRequestText as _ABAPTransportRequestText on $projection.TransportRequestID = _ABAPTransportRequestText.TransportRequestID
  composition [0..*] of ZI_EinvTableMappingSer as _EinvTableMappingSer
{
  @UI.facet: [ {
    id: 'ZI_EinvTableMappingSer', 
    purpose: #STANDARD, 
    type: #LINEITEM_REFERENCE, 
    label: 'Einv: Table Mapping Serial', 
    position: 1 , 
    targetElement: '_EinvTableMappingSer'
  } ]
  @UI.lineItem: [ {
    position: 1 
  } ]
  key 1 as SingletonID,
  _EinvTableMappingSer,
  @UI.hidden: true
  max( ZTB_EINV_SERIAL.LAST_CHANGED_AT ) as LastChangedAtMax,
  @ObjectModel.text.association: '_ABAPTransportRequestText'
  @UI.identification: [ {
    position: 1 , 
    type: #WITH_INTENT_BASED_NAVIGATION, 
    semanticObjectAction: 'manage'
  } ]
  @Consumption.semanticObject: 'CustomizingTransport'
  cast( '' as SXCO_TRANSPORT) as TransportRequestID,
  _ABAPTransportRequestText
}
where I_Language.Language = $session.system_language
