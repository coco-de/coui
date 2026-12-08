import 'docs_surface_capture_request.dart';
import 'docs_surface_context_audit.dart';

/// A local source read and its diagnostic audit, without eligibility proof.
typedef DocsSurfacePacketRecord = ({
  DocsSurfaceCaptureRecord sourceRecord,
  DocsSurfaceContextAuditRow audit,
});
