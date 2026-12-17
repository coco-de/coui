/// Size enum for the horizontal navigation bar.
library;

/// The height step a bottom `NavigationBar` (`mode: bar`) draws at.
///
/// Read only by a `CoreNavigationBarMode.bar` bar; the rail and the
/// sidebar keep their own density whatever this says. Two steps because the
/// two platforms a phone bar ships on state two heights: Material's 80 with
/// no home indicator, and iOS's 49-tall tab area that sits above one.
enum CoreNavigationBarSize {
  /// Small — the iOS tab area: a 49-tall bar of 24px glyphs with an 11px
  /// caption, colour alone marking the selection. Pick it on a device with a
  /// home indicator; the platform still adds that inset below the bar.
  sm,

  /// Medium — the 80-tall Material bar. The default.
  md;

  /// Widget default size. Flutter / Web `NavigationBar` constructors
  /// reference this so neither platform diverges silently.
  static const CoreNavigationBarSize defaultSize = md;
}
