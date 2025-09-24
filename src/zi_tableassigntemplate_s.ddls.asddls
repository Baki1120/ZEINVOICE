@EndUserText.label: 'Table assign template ID & Series ID Sin'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.semanticKey: [ 'SingletonID' ]
@UI: {
  headerInfo: {
    typeName: 'TableAssignTemplAll'
  }
}
define root view entity ZI_TableAssignTemplate_S
  as select from I_Language
    left outer join ztb_einv_asgn on 0 = 0
  association [0..*] to I_ABAPTransportRequestText as _ABAPTransportRequestText on $projection.TransportRequestID = _ABAPTransportRequestText.TransportRequestID
  composition [0..*] of ZI_TableAssignTemplate as _TableAssignTemplate
{
  @UI.facet: [ {
    id: 'ZI_TableAssignTemplate', 
    purpose: #STANDARD, 
    type: #LINEITEM_REFERENCE, 
    label: 'Table assign template ID & Series ID', 
    position: 1 , 
    targetElement: '_TableAssignTemplate'
  } ]
  @UI.lineItem: [ {
    position: 1 
  } ]
  key 1 as SingletonID,
  _TableAssignTemplate,
  @UI.hidden: true
  max( ztb_einv_asgn.last_changed_at ) as LastChangedAtMax,
  @ObjectModel.text.association: '_ABAPTransportRequestText'
  @UI.identification: [ {
    position: 1 , 
    type: #WITH_INTENT_BASED_NAVIGATION, 
    semanticObjectAction: 'manage'
  } ]
  @Consumption.semanticObject: 'CustomizingTransport'
  cast( '' as sxco_transport) as TransportRequestID,
  _ABAPTransportRequestText
}
where I_Language.Language = $session.system_language
