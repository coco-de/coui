import 'package:flutter/foundation.dart';

/// 테이블 리사이즈 컨트롤러
///
/// 컬럼 너비와 행 높이를 관리하는 ChangeNotifier
class TableResizeController extends ChangeNotifier {
  /// TableResizeController 생성자
  ///
  /// [columnWidths] - 초기 컬럼 너비 맵 (인덱스 → 너비)
  /// [rowHeights] - 초기 행 높이 맵 (인덱스 → 높이)
  /// [defaultRowHeight] - 기본 행 높이 (기본값: 48.0)
  /// [minColumnWidth] - 최소 컬럼 너비 (기본값: 50.0)
  /// [minRowHeight] - 최소 행 높이 (기본값: 32.0)
  TableResizeController({
    Map<int, double>? columnWidths,
    Map<int, double>? rowHeights,
    this.defaultRowHeight = 48.0,
    this.minColumnWidth = 50.0,
    this.minRowHeight = 32.0,
  }) : _columnWidths = Map<int, double>.from(columnWidths ?? {}),
       _rowHeights = Map<int, double>.from(rowHeights ?? {});

  /// 컬럼 너비 맵
  final Map<int, double> _columnWidths;

  /// 행 높이 맵
  final Map<int, double> _rowHeights;

  /// 기본 행 높이
  final double defaultRowHeight;

  /// 최소 컬럼 너비
  final double minColumnWidth;

  /// 최소 행 높이
  final double minRowHeight;

  /// 컬럼 너비 가져오기
  ///
  /// [index] - 컬럼 인덱스
  /// [defaultWidth] - 기본 너비 (컬럼 정의에서 제공)
  double getColumnWidth(int index, double defaultWidth) {
    return _columnWidths[index] ?? defaultWidth;
  }

  /// 행 높이 가져오기
  ///
  /// [index] - 행 인덱스
  double getRowHeight(int index) {
    return _rowHeights[index] ?? defaultRowHeight;
  }

  /// 컬럼 너비 설정
  ///
  /// [index] - 컬럼 인덱스
  /// [width] - 새 너비
  /// [minWidth] - 최소 너비 (선택적, 미지정 시 [minColumnWidth])
  /// [maxWidth] - 최대 너비 (선택적)
  void setColumnWidth(
    int index,
    double width, {
    double? minWidth,
    double? maxWidth,
  }) {
    final clampedWidth = width.clamp(
      minWidth ?? minColumnWidth,
      maxWidth ?? double.infinity,
    );
    if (_columnWidths[index] != clampedWidth) {
      _columnWidths[index] = clampedWidth;
      notifyListeners();
    }
  }

  /// 행 높이 설정
  ///
  /// [index] - 행 인덱스
  /// [height] - 새 높이
  /// [maxHeight] - 최대 높이 (선택적)
  void setRowHeight(int index, double height, {double? maxHeight}) {
    final clampedHeight = height.clamp(
      minRowHeight,
      maxHeight ?? double.infinity,
    );
    if (_rowHeights[index] != clampedHeight) {
      _rowHeights[index] = clampedHeight;
      notifyListeners();
    }
  }

  /// 컬럼 너비 델타 적용
  ///
  /// [index] - 컬럼 인덱스
  /// [delta] - 너비 변경량
  /// [currentWidth] - 현재 너비
  /// [minWidth] - 최소 너비 (선택적)
  /// [maxWidth] - 최대 너비 (선택적)
  void adjustColumnWidth(
    int index,
    double delta,
    double currentWidth, {
    double? minWidth,
    double? maxWidth,
  }) {
    final newWidth = getColumnWidth(index, currentWidth) + delta;
    setColumnWidth(index, newWidth, minWidth: minWidth, maxWidth: maxWidth);
  }

  /// 행 높이 델타 적용
  ///
  /// [index] - 행 인덱스
  /// [delta] - 높이 변경량
  /// [maxHeight] - 최대 높이 (선택적)
  void adjustRowHeight(int index, double delta, {double? maxHeight}) {
    final newHeight = getRowHeight(index) + delta;
    setRowHeight(index, newHeight, maxHeight: maxHeight);
  }

  /// 컬럼 너비 초기화
  ///
  /// [index] - 컬럼 인덱스 (null이면 모든 컬럼)
  void resetColumnWidth([int? index]) {
    if (index != null) {
      if (_columnWidths.containsKey(index)) {
        _columnWidths.remove(index);
        notifyListeners();
      }
    } else if (_columnWidths.isNotEmpty) {
      _columnWidths.clear();
      notifyListeners();
    }
  }

  /// 행 높이 초기화
  ///
  /// [index] - 행 인덱스 (null이면 모든 행)
  void resetRowHeight([int? index]) {
    if (index != null) {
      if (_rowHeights.containsKey(index)) {
        _rowHeights.remove(index);
        notifyListeners();
      }
    } else if (_rowHeights.isNotEmpty) {
      _rowHeights.clear();
      notifyListeners();
    }
  }

  /// 모든 리사이즈 상태 초기화
  void resetAll() {
    final hadChanges = _columnWidths.isNotEmpty || _rowHeights.isNotEmpty;
    _columnWidths.clear();
    _rowHeights.clear();
    if (hadChanges) {
      notifyListeners();
    }
  }

  /// 현재 컬럼 너비 맵 복사본 반환
  Map<int, double> get columnWidths => .unmodifiable(_columnWidths);

  /// 현재 행 높이 맵 복사본 반환
  Map<int, double> get rowHeights => .unmodifiable(_rowHeights);
}
