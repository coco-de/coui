import 'package:meta/meta.dart';

/// 테이블 정렬 방향
enum TableSortDirection {
  /// 오름차순
  ascending,

  /// 내림차순
  descending,

  /// 정렬 없음
  none,
}

/// 테이블 정렬 상태
///
/// [TField]는 정렬 필드 타입 (예: BookSortField, UserSortField)
@immutable
final class TableSortState<TField> {
  /// TableSortState 생성자
  const TableSortState({
    this.field,
    this.direction = TableSortDirection.none,
  });

  /// 정렬 필드
  final TField? field;

  /// 정렬 방향
  final TableSortDirection direction;

  /// 정렬 여부
  bool get isSorted => field != null && direction != .none;

  /// 정렬 상태 토글
  ///
  /// - 다른 필드 클릭: 해당 필드 오름차순
  /// - 같은 필드 오름차순 → 내림차순
  /// - 같은 필드 내림차순 → 정렬 없음
  /// - 정렬 없음 → 오름차순
  ///
  /// **주의**: 반환 시 `const TableSortState()` 대신 `TableSortState<TField>()`를
  /// 사용해야 합니다. `const` 생성자는 컴파일 타임에 타입이 결정되어
  /// 제네릭 타입 `TField`가 `Never`로 추론되는 문제가 발생합니다.
  TableSortState<TField> toggle(TField targetField) {
    if (field != targetField) {
      return TableSortState(
        field: targetField,
        direction: .ascending,
      );
    }
    switch (direction) {
      case .ascending:
        return TableSortState(
          field: targetField,
          direction: .descending,
        );
      case .descending:
        return TableSortState();
      case .none:
        return TableSortState(
          field: targetField,
          direction: .ascending,
        );
    }
  }

  /// 특정 필드가 현재 정렬 중인지 확인
  bool isSortedBy(TField targetField) => field == targetField && isSorted;

  /// 특정 필드의 정렬 방향 반환
  TableSortDirection getDirectionFor(TField targetField) {
    if (field == targetField) {
      return direction;
    }
    return .none;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TableSortState<TField> &&
        other.field == field &&
        other.direction == direction;
  }

  @override
  int get hashCode => Object.hash(field, direction);

  @override
  String toString() =>
      'TableSortState(field: ${field ?? ''}, direction: $direction)';
}
