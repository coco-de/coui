import 'docs_playground_binding.dart';

/// Uses the same first synchronous exchange, then the unchanged legacy script.
/// A second binding call in that script receives the exact cached first reply.
String docsContextAuditObservationScript(String underlyingScript) =>
    '''
(request) => {
  const binding=($docsPlaygroundRequestBindingScript)(request);
  if(binding.error)throw new Error(binding.error);
  if(!binding.applied||!binding.docsSurfaceRecord||!binding.validateCurrentBinding())
    throw new Error('DOCS_SURFACE_CURRENT_RESPONSE_REQUIRED');
  const observed=JSON.parse(($underlyingScript)(request));
  if(!binding.validateCurrentBinding())throw new Error('DOCS_SURFACE_CHANGED_DURING_LEGACY_READ');
  let outcome=binding.docsContextAuditOutcome||{context:null,reason:'DOCS_CONTEXT_CURRENT_RESPONSE_REQUIRED'};
  if(outcome.context!==null&&(!binding.validateCurrentContextAudit||binding.validateCurrentContextAudit()!==true))
    outcome={context:null,reason:'DOCS_CONTEXT_CHANGED_DURING_LEGACY_READ'};
  return JSON.stringify({...observed,docsContextAudit:outcome});
}
''';
