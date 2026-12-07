import 'package:coui_web/src/internal/surface_dom_owner_contract.dart';
import 'package:jaspr/jaspr.dart';

/// This platform cannot register actual client DOM ownership.
const bool kSupportsSurfaceDomRegistration = false;

/// Rejects client-only registration on VM and server platforms.
void Function() registerSurfaceDomComponent(
  BuildContext context,
  DomComponent declaration,
  void Function() requireCommitCurrent, {
  SurfaceDomCommitAck Function()? readCommit,
  SurfaceDomCommitter? commitPatch,
}) => throw UnsupportedError('Normal surface DOM registration is client-only.');

/// Rejects client-only DOM commit reads on VM and server platforms.
SurfaceDomCommitAck readSurfaceDomCommit(
  BuildContext context,
  DomComponent declaration,
  Object sourceEpoch,
  int sequence,
  void Function() requireSourceCurrent,
) => throw UnsupportedError('Normal surface DOM registration is client-only.');
