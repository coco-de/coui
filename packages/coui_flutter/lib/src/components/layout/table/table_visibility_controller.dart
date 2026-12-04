import 'package:flutter/foundation.dart';

/// 테이블 컬럼 가시성 컨트롤러
///
/// 테이블에서 표시할 컬럼을 관리하는 ChangeNotifier입니다.
/// 숨겨진 컬럼의 인덱스를 Set으로 관리합니다.
///
class TableVisibilityController extends ChangeNotifier {
  /// TableVisibilityController 생성자
  ///
  /// [hiddenColumns] - 초기에 숨길 컬럼 인덱스 Set
  TableVisibilityController({
    Set<int>? hiddenColumns,
  }) : _hiddenColumns = Set<int>.from(hiddenColumns ?? {});

  /// 숨겨진 컬럼 인덱스 Set
  final Set<int> _hiddenColumns;

  /// 컬럼이 표시 중인지 확인
  ///
  /// [index] - 컬럼 인덱스
  /// 반환값: 컬럼이 표시 중이면 true
  bool isColumnVisible(int index) => !_hiddenColumns.contains(index);

  /// 컬럼이 숨겨져 있는지 확인
  ///
  /// [index] - 컬럼 인덱스
  /// 반환값: 컬럼이 숨겨져 있으면 true
  bool isColumnHidden(int index) => _hiddenColumns.contains(index);

  /// 컬럼 가시성 설정
  ///
  /// [index] - 컬럼 인덱스
  /// [visible] - 표시 여부 (true: 표시, false: 숨김)
  void setColumnVisibility(int index, {required bool visible}) {
    final changed = visible
        ? _hiddenColumns.remove(index)
        : _hiddenColumns.add(index);

    if (changed) {
      notifyListeners();
    }
  }

  /// 컬럼 가시성 토글
  ///
  /// [index] - 컬럼 인덱스
  void toggleColumnVisibility(int index) {
    if (_hiddenColumns.contains(index)) {
      _hiddenColumns.remove(index);
    } else {
      _hiddenColumns.add(index);
    }
    notifyListeners();
  }

  /// 모든 컬럼 표시
  void showAllColumns() {
    if (_hiddenColumns.isNotEmpty) {
      _hiddenColumns.clear();
      notifyListeners();
    }
  }

  /// 여러 컬럼 숨기기
  ///
  /// [indices] - 숨길 컬럼 인덱스 목록
  void hideColumns(Iterable<int> indices) {
    final previousLength = _hiddenColumns.length;
    _hiddenColumns.addAll(indices);

    if (_hiddenColumns.length != previousLength) {
      notifyListeners();
    }
  }

  /// 여러 컬럼 표시
  ///
  /// [indices] - 표시할 컬럼 인덱스 목록
  void showColumns(Iterable<int> indices) {
    final previousLength = _hiddenColumns.length;
    _hiddenColumns.removeAll(indices);

    if (_hiddenColumns.length != previousLength) {
      notifyListeners();
    }
  }

  /// 숨겨진 컬럼 수
  int get hiddenColumnCount => _hiddenColumns.length;

  /// 숨겨진 컬럼이 있는지 여부
  bool get hasHiddenColumns => _hiddenColumns.isNotEmpty;

  /// 숨겨진 컬럼 인덱스 Set (읽기 전용)
  Set<int> get hiddenColumns => .unmodifiable(_hiddenColumns);

  /// 주어진 컬럼 인덱스 목록에서 표시 중인 것만 필터링
  ///
  /// [columnCount] - 전체 컬럼 수
  /// 반환값: 표시 중인 컬럼 인덱스 리스트
  List<int> getVisibleColumnIndices(int columnCount) {
    return List.generate(
      columnCount,
      (idx) => idx,
    ).where((idx) => !_hiddenColumns.contains(idx)).toList();
  }

  /// 상태 초기화 (모든 컬럼 표시)
  void reset() {
    showAllColumns();
  }
}
