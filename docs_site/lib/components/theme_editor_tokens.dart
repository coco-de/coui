const editorColors = {
  '표면과 텍스트': {
    'surface': '기본 표면',
    'surface-container': '컨테이너',
    'surface-container-high': '강조 컨테이너',
    'on-surface': '본문',
    'on-surface-variant': '보조 텍스트',
    'outline-variant': '윤곽선',
    'inverse-surface': '반전 표면',
    'inverse-on-surface': '반전 텍스트',
  },
  '브랜드와 상호작용': {
    'primary': '기본 강조색',
    'on-primary': '강조색 위 텍스트',
    'primary-hover': '호버',
    'primary-pressed': '눌림',
    'focus-ring': '포커스 링',
    'secondary': '보조 강조색',
    'on-secondary': '보조색 위 텍스트',
    'tertiary': '세 번째 강조색',
    'on-tertiary': '세 번째 색 위 텍스트',
  },
  '상태 색상': {
    'info': '정보',
    'on-info': '정보 텍스트',
    'success': '성공',
    'on-success': '성공 텍스트',
    'warning': '경고',
    'on-warning': '경고 텍스트',
    'warning-solid': '진한 경고 바탕',
    'on-warning-solid': '진한 경고 텍스트',
    'error': '오류',
    'on-error': '오류 텍스트',
  },
};

typedef EditorMeasure = ({String label, int min, int max, num step, String unit});
const Map<String, EditorMeasure> editorMeasures = {
  'radius-6': (label: '배지 모서리', min: 0, max: 40, step: 1, unit: 'px'),
  'radius-10': (label: '입력·버튼 모서리', min: 0, max: 40, step: 1, unit: 'px'),
  'radius-16': (label: '카드 모서리', min: 0, max: 48, step: 1, unit: 'px'),
  'stroke-width-1': (label: '테두리 두께', min: 0, max: 6, step: 1, unit: 'px'),
  'size-40': (label: '컨트롤 높이', min: 24, max: 64, step: 1, unit: 'px'),
  'space-16': (label: '카드 안쪽 여백', min: 4, max: 40, step: 1, unit: 'px'),
  'text-body-medium-size': (label: '본문 크기', min: 12, max: 24, step: 1, unit: 'px'),
  'duration-150': (label: '호버 전환 시간', min: 0, max: 500, step: 1, unit: 'ms'),
  'duration-200': (label: '상태 전환 시간', min: 0, max: 500, step: 1, unit: 'ms'),
  'duration-300': (label: '등장 시간', min: 0, max: 600, step: 1, unit: 'ms'),
  'shadow-strength': (label: '그림자 강도', min: 0, max: 2, step: 0.1, unit: ''),
};

final editorFieldLimits = {
  for (final group in editorColors.values)
    for (final key in group.keys) key: null,
  for (final entry in editorMeasures.entries) entry.key: [entry.value.min, entry.value.max, entry.value.step],
};
