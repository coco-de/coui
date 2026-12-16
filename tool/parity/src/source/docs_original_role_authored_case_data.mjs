import {isDeepStrictEqual} from 'node:util';
import {originalRoleValueSha256} from './docs_live_source_root_journal.mjs';

// These codecs compare retained DATA. They never enroll, accept, sample, call a
// guard, or turn a historical result (including a complete one) into authority.
const gates = ['sourceAuthenticated', 'sharedCaseAuthenticated', 'sharedFrameProved',
  'constraintCorrespondenceProved', 'textScaleEquivalenceProved', 'cropCorrespondenceProved',
  'wholePaintExtentProved', 'pairEligible'];
const unproved = Object.fromEntries(gates.map(key => [key, false]));
const profile = 'original-button-role-authored-cases-v1';
const namespace = 'docs-original-role-authored-case-control-v1';
const scope = 'accepted-normal-original-role-authored-case-only';
const sourceProfile = 'original-button-role-groups-v1';
const text = value => typeof value === 'string' && value.trim().length > 0;
const nullableText = value => value === null || text(value);
const digest = value => typeof value === 'string' && /^[0-9a-f]{64}$/.test(value);
const integer = value => Number.isSafeInteger(value) && value >= 0;
function requireData(condition, message) {
  if (!condition) throw new TypeError(`Original authored-role data: ${message}`);
}
function closed(value, keys, label) {
  requireData(value !== null && typeof value === 'object' && !Array.isArray(value) &&
    isDeepStrictEqual(Object.keys(value).sort(), [...keys].sort()), `${label} keys changed`);
}
function falseGates(value) {
  requireData(gates.every(key => value[key] === false), 'historical gates must remain false');
}
function same(actual, expected, label) {
  requireData(isDeepStrictEqual(actual, expected), `${label} changed`);
}
function copy(value, depth = 0, seen = new Set(), budget = {nodes: 0}) {
  requireData(depth <= 64 && ++budget.nodes <= 500000, 'bounded JSON required');
  if (value === null || typeof value === 'string' || typeof value === 'boolean') return value;
  if (typeof value === 'number') {
    requireData(Number.isFinite(value) && (!Number.isInteger(value) || Number.isSafeInteger(value)),
      'finite exact JSON number required');
    return value;
  }
  requireData(value && typeof value === 'object' && !seen.has(value) &&
    (Array.isArray(value) || Object.getPrototypeOf(value) === Object.prototype ||
      Object.getPrototypeOf(value) === null), 'plain acyclic JSON required');
  seen.add(value);
  const descriptors = Object.getOwnPropertyDescriptors(value);
  requireData(Reflect.ownKeys(value).every(key => typeof key === 'string') &&
    Object.values(descriptors).every(row => Object.hasOwn(row, 'value')), 'JSON accessors forbidden');
  let result;
  if (Array.isArray(value)) {
    requireData(isDeepStrictEqual(Object.keys(value),
      Array.from({length: value.length}, (_, index) => String(index))), 'dense JSON array required');
    result = value.map(row => copy(row, depth + 1, seen, budget));
  } else {
    requireData(Object.values(descriptors).every(row => row.enumerable), 'enumerable JSON required');
    result = Object.fromEntries(Object.keys(value).map(key =>
      [key, copy(descriptors[key].value, depth + 1, seen, budget)]));
  }
  seen.delete(value);
  return Object.freeze(result);
}

function semanticFacts(selection) {
  closed(selection, ['kind', 'component', 'name', 'props', 'label'], 'selection');
  const props = selection.props;
  requireData(selection.kind === 'props' && selection.component === 'button' && selection.name === null &&
    (selection.label === null || typeof selection.label === 'string') && props &&
    typeof props === 'object' && !Array.isArray(props) && Object.entries(props).every(([key, value]) =>
      ['variant', 'size', 'shape', 'leading', 'trailing'].includes(key) && typeof value === 'string') &&
    (props.variant === undefined || ['primary', 'secondary', 'tonal', 'outline', 'ghost', 'plain',
      'destructive'].includes(props.variant)) &&
    (props.size === undefined || ['xs', 'sm', 'md', 'lg', 'xl', 'xl2'].includes(props.size)) &&
    (props.shape === undefined || props.shape === 'rectangle') &&
    (props.leading === undefined || props.leading === 'trash-2') && props.trailing === undefined,
  'unsupported constructor recipe');
  return {component: 'button', variant: props.variant ?? 'primary', size: props.size ?? 'md',
    shape: props.shape ?? 'rectangle', role: 'content', enabledDeclaration: null,
    expanded: false, href: null, external: false, hasOnPressed: true,
    hasButtonStyleOverride: false, hasAlignmentOverride: false, hasMarginAlignmentOverride: false,
    disableTransition: false, disableFocusOutline: false, disableHoverEffect: false,
    leadingIconId: props.leading === undefined ? null : 'lucide:trash-2', trailingIconId: null,
    childKind: 'plain-CoUI-Text', childText: selection.label ?? '버튼', childDeclaredInputs: {
      style: null, textSpan: null, softWrap: null, overflow: null, maxLines: null,
      textAlign: null, textDirection: null, locale: null, semanticsLabel: null, textScaler: null}};
}

function orderedFacts(value) {
  requireData(value && typeof value === 'object' &&
    (value.leadingIconId === null || value.leadingIconId === 'lucide:trash-2'),
  'plain constructor facts required');
  const expected = semanticFacts({kind: 'props', component: 'button', name: null,
    label: value.childText, props: {variant: value.variant, size: value.size, shape: value.shape,
      ...(value.leadingIconId === null ? {} : {leading: 'trash-2'})}});
  same(value, expected, 'constructor facts');
  return expected;
}

function sourceDeclaration(group) {
  closed(group, ['schemaVersion', 'kind', 'profile', 'slot', 'originalKey', 'roles', ...gates],
    'source declaration group');
  requireData(group.schemaVersion === 2 && integer(group.slot) && text(group.originalKey) &&
    group.kind === 'original-docs-button-role-source-origin-group-v2' && group.profile === sourceProfile &&
    Array.isArray(group.roles) && group.roles.length > 0, 'source declaration selectors changed');
  falseGates(group);
  for (const [index, role] of group.roles.entries()) {
    closed(role, ['roleSlot', 'sourceRole', 'requestSha256', 'declarationSha256'], 'source declaration role');
    requireData(integer(role.roleSlot) && role.roleSlot === index && text(role.sourceRole) &&
      digest(role.requestSha256) && digest(role.declarationSha256), 'source role tuple changed');
  }
}

function authoredRole(value, original, sourceRole, expectedFacts, expectedTag) {
  closed(value, ['quantityId', 'originalKey', 'groupSlot', 'roleSlot', 'sourceRole', 'sceneTag',
    'requestSha256', 'declarationSha256', 'semanticDeclaration', 'authoredCaseSha256', ...gates], 'authored role');
  requireData(integer(value.groupSlot) && integer(value.roleSlot) && digest(value.authoredCaseSha256),
    'typed authored selectors required');
  const declaration = {quantityId: 'docs-original-button-role-authored-case-v1',
    originalKey: original.originalKey, groupSlot: original.slot, roleSlot: sourceRole.roleSlot,
    sourceRole: sourceRole.sourceRole, sceneTag: expectedTag,
    requestSha256: sourceRole.requestSha256, declarationSha256: sourceRole.declarationSha256,
    semanticDeclaration: expectedFacts};
  same(value, {...declaration, authoredCaseSha256: originalRoleValueSha256(declaration), ...unproved},
    'authored declaration');
}

function checkedGroup(group) {
  closed(group, ['schemaVersion', 'kind', 'originalGroup', 'roles', ...gates], 'authored group');
  requireData(group.schemaVersion === 1 && group.kind === 'original-docs-button-role-authored-case-group-v1' &&
    Array.isArray(group.roles), 'authored group schema changed');
  falseGates(group); sourceDeclaration(group.originalGroup);
  requireData(group.roles.length === group.originalGroup.roles.length, 'complete authored role roster required');
  for (const [index, role] of group.roles.entries()) {
    requireData(['SizeSpec', 'Card', 'VariantRow'].includes(role.sceneTag), 'unknown normal scene');
    // The book validator derives these facts from the retained request. Here a
    // checked group is rechecked internally without consulting any live input.
    authoredRole(role, group.originalGroup, group.originalGroup.roles[index],
      orderedFacts(role.semanticDeclaration), role.sceneTag);
  }
}

/** Validate a book against the exact prefactory roster. Returns frozen data. */
export function validateOriginalRoleAuthoredCaseBook(value, {roster}) {
  value = copy(value); roster = copy(roster);
  closed(value, ['schemaVersion', 'kind', 'profile', 'groups', ...gates], 'authored book');
  requireData(value.schemaVersion === 1 && value.kind === 'original-docs-button-role-authored-case-book-v1' &&
    value.profile === profile && Array.isArray(roster) && roster.length > 0 &&
    Array.isArray(value.groups) && value.groups.length === roster.length, 'book schema/roster changed');
  falseGates(value);
  const keys = new Set(); let previous = -1;
  for (const [index, group] of value.groups.entries()) {
    const row = roster[index]; checkedGroup(group);
    requireData(integer(row.slot) && row.slot > previous && text(row.originalKey) &&
      !keys.has(row.originalKey) && Array.isArray(row.roles) && row.roles.length === group.roles.length,
    'ordered distinct known roster required');
    same(group.originalGroup, row.group, 'known source group');
    requireData(row.slot === row.group.slot && row.originalKey === row.group.originalKey,
      'known roster identity changed');
    for (const [roleIndex, role] of group.roles.entries()) {
      const known = row.roles[roleIndex], tuple = group.originalGroup.roles[roleIndex];
      requireData(integer(known.roleSlot) && known.roleSlot === roleIndex &&
        known.sourceRole === tuple.sourceRole && known.requestValueSha256 === tuple.requestSha256 &&
        known.declarationSha256 === tuple.declarationSha256 &&
        originalRoleValueSha256(known.request) === tuple.requestSha256, 'known role/request changed');
      const parameters = known.request.context?.constraintParameters;
      requireData(parameters && ['SizeSpec', 'Card', 'VariantRow'].includes(parameters.sceneTag) &&
        parameters.sourceRole === tuple.sourceRole && parameters.selectionIndex === roleIndex &&
        integer(parameters.selectionIndex), 'known selection tuple changed');
      authoredRole(role, group.originalGroup, tuple, semanticFacts(parameters.selection), parameters.sceneTag);
    }
    previous = row.slot; keys.add(row.originalKey);
  }
  // Exercise the same typed digest used by the Dart book/group/role data.
  originalRoleValueSha256(value);
  return value;
}

function sourceHistory(sourceGroup, group, runId, platform) {
  closed(sourceGroup, ['schemaVersion', 'kind', 'profile', 'runId', 'slot', 'originalKey',
    'platform', 'roles', 'failure', ...gates], 'historical sources');
  const original = group.originalGroup;
  requireData(sourceGroup.schemaVersion === 2 && sourceGroup.kind ===
    'historical-docs-original-role-source-origin-sources-v2' && sourceGroup.profile === sourceProfile &&
    integer(sourceGroup.slot) && sourceGroup.slot === original.slot && sourceGroup.originalKey === original.originalKey &&
    sourceGroup.runId === runId && sourceGroup.platform === platform && nullableText(sourceGroup.failure) &&
    Array.isArray(sourceGroup.roles) && sourceGroup.roles.length === group.roles.length,
  'historical sources correlation changed'); falseGates(sourceGroup);
  for (const [index, row] of sourceGroup.roles.entries()) {
    const role = original.roles[index];
    closed(row, ['roleSlot', 'sourceRole', 'requestSha256', 'declarationSha256', 'status',
      'sourceLiteral', 'history', 'failure'], 'historical source role');
    requireData(integer(row.roleSlot) && row.roleSlot === index && row.sourceRole === role.sourceRole &&
      row.requestSha256 === role.requestSha256 && row.declarationSha256 === role.declarationSha256 &&
      ['not-attempted', 'registered', 'completed', 'pending', 'accepted', 'failed'].includes(row.status) &&
      nullableText(row.sourceLiteral) && nullableText(row.failure), 'historical source tuple changed');
    if (row.history !== null) {
      const history = row.history;
      closed(history, ['schemaVersion', 'kind', 'runId', 'key', 'sourceRole', 'platform', 'status',
        'requestValueSha256', 'declarationSha256', 'sourceLiteral', 'sourceRecordValueSha256',
        'failure', 'retentionFailure', ...gates], 'historical source history');
      requireData(history.schemaVersion === 1 && history.kind === 'historical-live-source-transaction' &&
        history.runId === runId && history.key === original.originalKey && history.sourceRole === role.sourceRole &&
        history.platform === platform && history.requestValueSha256 === role.requestSha256 &&
        history.declarationSha256 === role.declarationSha256 && nullableText(history.failure) &&
        nullableText(history.retentionFailure) && ['registered', 'preparing', 'pending', 'accepting',
          'accepted', 'failed'].includes(history.status), 'historical transaction changed');
      falseGates(history);
      if (history.sourceLiteral === null) requireData(history.sourceRecordValueSha256 === null &&
        history.status !== 'accepted', 'history source bytes missing');
      else requireData(text(history.sourceLiteral) && history.sourceLiteral === row.sourceLiteral &&
        digest(history.sourceRecordValueSha256) &&
        originalRoleValueSha256(JSON.parse(history.sourceLiteral)) === history.sourceRecordValueSha256,
      'history source literal/hash changed');
    }
    if (row.status === 'not-attempted') requireData(row.sourceLiteral === null && row.history === null &&
      row.failure === null, 'unattempted source gained history');
    if (row.status === 'completed') requireData(text(row.sourceLiteral), 'completed source bytes missing');
    if (['pending', 'accepted'].includes(row.status)) requireData(text(row.sourceLiteral) &&
      row.history?.status === row.status && (row.status !== 'accepted' || row.failure === null),
    'source status/history changed');
  }
}

function projection(value, role, history, runId, platform) {
  closed(value, ['schemaVersion', 'kind', 'namespace', 'scope', 'runId', 'originalKey', 'groupSlot',
    'roleSlot', 'sourceRole', 'platform', 'authoredCaseSha256', 'requestSha256', 'declarationSha256',
    'sourceSha256', 'normalEntry', 'normalSceneFactoryCalls', 'internalPropsFactoryCalls',
    'semanticDeclaration', ...gates], 'authored projection');
  requireData(integer(value.groupSlot) && integer(value.roleSlot) && integer(value.normalSceneFactoryCalls) &&
    history && text(history.sourceLiteral) && digest(history.sourceRecordValueSha256),
  'projection requires its retained source history');
  const expected = {schemaVersion: 1, kind: 'historical-docs-original-role-authored-case-projection-v1',
    namespace, scope, runId, originalKey: role.originalKey, groupSlot: role.groupSlot,
    roleSlot: role.roleSlot, sourceRole: role.sourceRole, platform,
    authoredCaseSha256: role.authoredCaseSha256, requestSha256: role.requestSha256,
    declarationSha256: role.declarationSha256, sourceSha256: history.sourceRecordValueSha256,
    normalEntry: platform === 'flutter' ? 'NativeDocsSceneFrameMount._mount' :
      role.sceneTag === 'VariantRow' ? 'buildWebDocsVariantRow' : 'renderWebScene',
    normalSceneFactoryCalls: 1, internalPropsFactoryCalls: 'unobserved',
    semanticDeclaration: orderedFacts(role.semanticDeclaration), ...unproved};
  same(value, expected, 'projection facts/selectors');
  return expected;
}

/** Compare an ordered historical group. Partial data stays partial DATA. */
export function validateOriginalRoleAuthoredCaseProjection(value, {group, sourceGroup, runId, platform}) {
  value = copy(value); group = copy(group); sourceGroup = copy(sourceGroup);
  requireData(text(runId) && ['flutter', 'web'].includes(platform), 'fixed run/platform required');
  checkedGroup(group); sourceHistory(sourceGroup, group, runId, platform);
  closed(value, ['schemaVersion', 'kind', 'namespace', 'scope', 'runId', 'slot', 'originalKey',
    'platform', 'authoredGroupSha256', 'roles', 'failure', ...gates], 'authored projection group');
  requireData(value.schemaVersion === 1 && value.kind === 'historical-docs-original-role-authored-case-group-v1' &&
    value.namespace === namespace && value.scope === scope && value.runId === runId &&
    integer(value.slot) && value.slot === group.originalGroup.slot &&
    value.originalKey === group.originalGroup.originalKey && value.platform === platform &&
    value.authoredGroupSha256 === originalRoleValueSha256(group) && Array.isArray(value.roles) &&
    value.roles.length === group.roles.length && nullableText(value.failure), 'projection group changed');
  falseGates(value); let ended = false; let failed = false;
  for (const [index, row] of value.roles.entries()) {
    const role = group.roles[index];
    closed(row, ['roleSlot', 'sourceRole', 'requestSha256', 'declarationSha256', 'authoredCaseSha256',
      'status', 'projectionLiteral', 'failure', ...gates], 'authored outcome');
    requireData(integer(row.roleSlot) && row.roleSlot === role.roleSlot && row.sourceRole === role.sourceRole &&
      row.requestSha256 === role.requestSha256 && row.declarationSha256 === role.declarationSha256 &&
      row.authoredCaseSha256 === role.authoredCaseSha256 &&
      ['not-attempted', 'completed', 'failed'].includes(row.status) &&
      nullableText(row.projectionLiteral) && nullableText(row.failure), 'outcome tuple changed'); falseGates(row);
    if (row.projectionLiteral !== null) {
      const expected = projection(JSON.parse(row.projectionLiteral), role,
        sourceGroup.roles[index].history, runId, platform);
      requireData(row.projectionLiteral === JSON.stringify(expected), 'projection literal bytes changed');
    }
    if (row.status === 'completed') requireData(!ended && row.projectionLiteral !== null && row.failure === null,
      'completed prefix changed');
    if (row.status === 'failed') requireData(!ended && !failed && text(row.failure), 'failed role order changed');
    if (row.status === 'not-attempted') requireData(row.projectionLiteral === null && row.failure === null,
      'unattempted outcome gained data');
    if (row.status !== 'completed') ended = true;
    if (row.status === 'failed') failed = true;
  }
  requireData(ended ? text(value.failure) : value.failure === null, 'partial failure must remain explicit');
  return value;
}
