import 'legacy_surface_refraction_controls.dart' as legacy;
import 'surface_dom_boundary_controls.dart' as boundary;

/// Installs independent controls; each command runs in a fresh document.
void main() {
  boundary.main();
  legacy.installLegacySurfaceRefractionControls();
}
