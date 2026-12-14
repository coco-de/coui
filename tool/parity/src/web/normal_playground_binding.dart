import 'dart:convert';

import '../model/box_observation_source_spec.dart';
import 'docs_logical_frame_raster.dart';

const String kNormalPlaygroundMountedRoute =
    'mounted-normal-docs-playground-state-return-v1';

/// Acquires only the new actual normal State return. Correlation JSON is never
/// an owner; the returned validator closes over the live typed route.
String get normalPlaygroundRasterBindingScript =>
    docsLogicalFrameRasterLeaseScript(
      '''
  const expected=${jsonEncode(BoxObservationSourceSpec.docsPlayground.toJson())};
  if(logicalUnitId!==expected.logicalUnitId || sceneTag!=='Playground' ||
     request?.normalRoute!==${jsonEncode(kNormalPlaygroundMountedRoute)} ||
     typeof request.entryKey!=='string' || typeof request.sceneReference!=='string' ||
     JSON.stringify(request.source)!==JSON.stringify(expected))
    throw Error('NORMAL_PLAYGROUND_ORIGINAL_REQUEST_REQUIRED');
  const publication=globalThis.__couiNormalPlaygroundCapture;
  if(!publication || publication.route!==request.normalRoute ||
     publication.entryKey!==request.entryKey ||
     publication.sceneReference!==request.sceneReference ||
     typeof publication.acquire!=='function')
    throw Error('NORMAL_PLAYGROUND_ACTUAL_PUBLICATION_REQUIRED');
  const acquire=publication.acquire;
  const live=acquire.call(publication,request.entryKey,request.sceneReference);
  if(!live || !(live.stage instanceof Element) || typeof live.validate!=='function' ||
     typeof live.close!=='function' || typeof live.facts!=='string')
    throw Error('NORMAL_PLAYGROUND_ACTUAL_MOUNTED_LEASE_REQUIRED');
  const validate=live.validate,close=live.close,stage=live.stage;
  const facts=JSON.parse(live.facts);
  if(facts.route!==request.normalRoute || facts.entryKey!==request.entryKey ||
     facts.sceneReference!==request.sceneReference || facts.factoryCalls!==1)
    throw Error('NORMAL_PLAYGROUND_ORIGINAL_FACTORY_FACTS_REQUIRED');
  const binding={frameSource:stage,fieldUnitElement:stage,
    normalRouteFacts:facts,
    validateCurrentBinding:()=>globalThis.__couiNormalPlaygroundCapture===publication &&
      publication.acquire===acquire && live.stage===stage && live.validate===validate &&
      live.close===close && validate.call(live)===true,
    closeNormalLease:()=>close.call(live)};
''',
      readFields: 'normalRoute:binding.normalRouteFacts,',
      finishBinding: 'binding.closeNormalLease();',
    );

String normalPlaygroundReadyScript({
  required String entryKey,
  required String sceneReference,
}) =>
    '''
() => {
 const value=globalThis.__couiNormalPlaygroundCapture;
 return !!value && value.route===${jsonEncode(kNormalPlaygroundMountedRoute)} &&
   value.entryKey===${jsonEncode(entryKey)} &&
   value.sceneReference===${jsonEncode(sceneReference)} &&
   typeof value.acquire==='function';
}''';
