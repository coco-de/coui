import 'package:coui_web/src/internal/surface_dom_owner_contract.dart';
import 'package:jaspr/jaspr.dart';

const bool kSupportsSurfaceDomRegistration = false;

void Function() registerSurfaceDomComponent(
  BuildContext context,
  DomComponent declaration,
  void Function() requireCommitCurrent, {
  SurfaceDomCommitAck Function()? readCommit,
  SurfaceDomCommitter? commitPatch,
}) => throw UnsupportedError('Normal surface DOM registration is client-only.');

SurfaceDomCommitAck readSurfaceDomCommit(
  BuildContext context,
  DomComponent declaration,
  Object sourceEpoch,
  int sequence,
  void Function() requireSourceCurrent,
) => throw UnsupportedError('Normal surface DOM registration is client-only.');
