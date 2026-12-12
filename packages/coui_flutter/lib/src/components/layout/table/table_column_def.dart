import 'package:flutter/widgets.dart';

/// 테이블 컬럼 정의 클래스
///
/// 테이블의 각 컬럼에 대한 정보를 정의합니다.
/// 헤더 텍스트, 너비, 셀 빌더, 정렬, 리사이즈 설정 등을 포함합니다.
///
/// [T]는 테이블 아이템 타입
/// [TSortField]는 정렬 필드 타입 (예: BookSortField)
///
class TableColumnDef<T, TSortField> {
  /// TableColumnDef 생성자
  const TableColumnDef({
    required this.headerText,
    this.id,
    required this.width,
    required this.cellBuilder,
    this.alignment = Alignment.centerLeft,
    // 정렬 관련
    this.sortable = false,
    this.sortField,
    // 리사이즈 관련
    this.resizable = false,
    this.minWidth,
    this.maxWidth,
    // 가시성 관련
    this.hideable = true,
  });

  /// 컬럼 헤더에 표시할 텍스트
  final String headerText;

  /// Stable identity across column moves and translated headings.
  final Object? id;

  /// 컬럼의 너비 (픽셀)
  final double width;

  /// 셀 내용을 빌드하는 함수
  final Widget Function(BuildContext context, T item) cellBuilder;

  /// 헤더 텍스트 정렬 방식
  final Alignment alignment;

  // ===== 정렬 관련 =====

  /// 정렬 가능 여부
  ///
  /// true일 경우 헤더 클릭 시 정렬 토글
  final bool sortable;

  /// 서버 정렬 필드
  ///
  /// 서버 API에 전달할 정렬 필드 (예: BookSortField.title)
  final TSortField? sortField;

  // ===== 리사이즈 관련 =====

  /// 리사이즈 가능 여부
  ///
  /// true일 경우 컬럼 헤더의 끝 경계에 드래그 핸들 표시 (오른쪽에서 왼쪽으로 쓰는
  /// 언어에서는 왼쪽 경계). `Table.data`는 `enableColumnResize`도 켜야 하고,
  /// `expandColumnsToFill` 표의 마지막 컬럼은 남는 너비를 받으므로 핸들이 없다.
  final bool resizable;

  /// 최소 컬럼 너비
  ///
  /// 리사이즈 시 이 값보다 작아질 수 없음 (기본: 50.0)
  final double? minWidth;

  /// 최대 컬럼 너비
  ///
  /// 리사이즈 시 이 값보다 커질 수 없음 (기본: 무제한)
  final double? maxWidth;

  /// 최소 너비 반환 (기본값 적용)
  double get effectiveMinWidth => minWidth ?? 50.0;

  /// 최대 너비 반환 (기본값 적용)
  double? get effectiveMaxWidth => maxWidth;

  // ===== 가시성 관련 =====

  /// 숨김 가능 여부
  ///
  /// true일 경우 사용자가 컬럼 가시성 설정에서 이 컬럼을 숨길 수 있음
  /// false일 경우 필수 컬럼으로 항상 표시됨 (기본: true)
  final bool hideable;

  /// [factor] 배율로 확대한 사본을 반환합니다.
  ///
  /// `width`/`minWidth`/`maxWidth`(픽셀 치수)만 배율을 적용하고
  /// `headerText`/`cellBuilder`/`alignment` 등 나머지 필드는 그대로
  /// 유지합니다. 모바일/태블릿(`AdaptiveScaling`)에서 텍스트는 이미
  /// `theme.typography` 로 확대되므로, 컬럼 치수도 동일 배율로 확대해야
  /// 텍스트 대비 컬럼이 좁아 보이는 문제가 생기지 않습니다.
  TableColumnDef<T, TSortField> scaled(double factor) {
    if (factor == 1.0) return this;
    return TableColumnDef<T, TSortField>(
      headerText: headerText,
      id: id,
      width: width * factor,
      cellBuilder: cellBuilder,
      alignment: alignment,
      sortable: sortable,
      sortField: sortField,
      resizable: resizable,
      minWidth: minWidth == null ? null : minWidth! * factor,
      maxWidth: maxWidth == null ? null : maxWidth! * factor,
      hideable: hideable,
    );
  }
}
