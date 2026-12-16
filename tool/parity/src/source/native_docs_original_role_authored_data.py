"""Historical original-role DATA comparisons; never live source authority.

The v1 tagged JSON digest below is the existing Dart/JS data encoding. It only
compares pinned book/source payloads. Raw file pins use ordinary byte SHA256.
No function here enrolls, accepts, samples, invokes a guard, or creates proof.
"""
from __future__ import annotations

import json
import math
import struct
from typing import Any

from tool.parity.src.source.native_docs_live_source_parent import (
    ORIGIN_GATES, closed, decode, require, sha,
)

PROFILE = "original-button-role-authored-cases-v1"
NAMESPACE = "docs-original-role-authored-case-control-v1"
SCOPE = "accepted-normal-original-role-authored-case-only"


def value_sha256(value: Any) -> str:
    """Existing typed-JSON v1 DATA digest, not a file or authority digest."""
    nodes = 0
    def tagged(item: Any, depth: int = 0) -> Any:
        nonlocal nodes
        nodes += 1
        require(depth <= 64 and nodes <= 500000, "Bounded authored JSON data required")
        if item is None: return ["null"]
        if type(item) is bool: return ["boolean", item]
        if type(item) is str: return ["string", item]
        if type(item) in {int, float}:
            require(math.isfinite(item) and
                    (not float(item).is_integer() or abs(item) <= 9007199254740991),
                    "Exact finite authored JSON number required")
            return ["number", struct.pack(">d", 0.0 if item == 0 else item).hex()]
        if type(item) is list: return ["array", [tagged(child, depth + 1) for child in item]]
        require(type(item) is dict and all(type(key) is str for key in item),
                "Plain authored JSON data required")
        return ["object", [[key, tagged(item[key], depth + 1)]
                           for key in sorted(item, key=lambda key: key.encode("utf-16-be"))]]
    return sha(json.dumps(tagged(value), ensure_ascii=False, allow_nan=False,
                          separators=(",", ":")).encode("utf-8"))


def _same(actual: Any, expected: Any, message: str) -> None:
    require(value_sha256(actual) == value_sha256(expected), message)


def semantic_facts(selection: Any) -> dict[str, Any]:
    closed(selection, {"kind", "component", "name", "props", "label"})
    props = selection["props"]
    require(selection["kind"] == "props" and selection["component"] == "button" and
            selection["name"] is None and
            (selection["label"] is None or type(selection["label"]) is str) and
            type(props) is dict and set(props) <= {"variant", "size", "shape", "leading", "trailing"} and
            all(type(value) is str for value in props.values()) and
            props.get("variant", "primary") in {"primary", "secondary", "tonal", "outline", "ghost", "plain", "destructive"} and
            props.get("size", "md") in {"xs", "sm", "md", "lg", "xl", "xl2"} and
            props.get("shape", "rectangle") == "rectangle" and
            ("leading" not in props or props["leading"] == "trash-2") and "trailing" not in props,
            "Current plain-text original Button recipe required")
    return dict(component="button", variant=props.get("variant", "primary"),
        size=props.get("size", "md"), shape=props.get("shape", "rectangle"),
        role="content", enabledDeclaration=None, expanded=False, href=None, external=False,
        hasOnPressed=True, hasButtonStyleOverride=False, hasAlignmentOverride=False,
        hasMarginAlignmentOverride=False, disableTransition=False, disableFocusOutline=False,
        disableHoverEffect=False, leadingIconId=None if "leading" not in props else "lucide:trash-2",
        trailingIconId=None, childKind="plain-CoUI-Text",
        childText="버튼" if selection["label"] is None else selection["label"],
        childDeclaredInputs=dict.fromkeys(["style", "textSpan", "softWrap", "overflow", "maxLines",
            "textAlign", "textDirection", "locale", "semanticsLabel", "textScaler"]))


def validate_book(value: Any, cases: list[Any], rows: list[Any]) -> dict[str, Any]:
    closed(value, {"schemaVersion", "kind", "profile", "groups", *ORIGIN_GATES})
    require(type(value["schemaVersion"]) is int and value["schemaVersion"] == 1 and
            value["kind"] == "original-docs-button-role-authored-case-book-v1" and
            value["profile"] == PROFILE and type(value["groups"]) is list and
            len(value["groups"]) == len(cases) == len(rows) == 90 and
            all(value[gate] is False for gate in ORIGIN_GATES), "Full authored90 book required")
    for slot, (group, case, row) in enumerate(zip(value["groups"], cases, rows)):
        closed(group, {"schemaVersion", "kind", "originalGroup", "roles", *ORIGIN_GATES})
        require(type(group["schemaVersion"]) is int and group["schemaVersion"] == 1 and
                group["kind"] == "original-docs-button-role-authored-case-group-v1" and
                type(group["roles"]) is list and
                len(group["roles"]) == len(row["group"]["roles"]) and
                all(group[gate] is False for gate in ORIGIN_GATES), "Authored group order changed")
        original = group["originalGroup"]
        # Semantic digests normalize integer-valued doubles. Match Dart's
        # literal selector types before allowing the canonical SDK launch.
        require(type(original) is dict and type(original.get("schemaVersion")) is int and
                type(original.get("slot")) is int and type(original.get("roles")) is list and
                all(type(source) is dict and type(source.get("roleSlot")) is int
                    for source in original["roles"]),
                "Integer embedded original-group selectors required")
        _same(group["originalGroup"], row["group"], "Exact original group required")
        for index, (role, recipe, source) in enumerate(zip(group["roles"], case["roles"], row["group"]["roles"])):
            require(type(recipe["selectionIndex"]) is int and recipe["selectionIndex"] == index and
                    recipe["sourceRole"] == source["sourceRole"] and
                    value_sha256(recipe) == source["declarationSha256"],
                    "Exact original recipe declaration required")
            _same(recipe["selection"], case["originalScene"]["selections"][index],
                  "Original role selection changed")
            declaration = dict(quantityId="docs-original-button-role-authored-case-v1",
                originalKey=row["originalKey"], groupSlot=slot, roleSlot=index,
                sourceRole=source["sourceRole"], sceneTag=case["originalScene"]["tag"],
                requestSha256=source["requestSha256"], declarationSha256=source["declarationSha256"],
                semanticDeclaration=semantic_facts(recipe["selection"]))
            expected = dict(**declaration, authoredCaseSha256=value_sha256(declaration), **ORIGIN_GATES)
            _same(role, expected, "Pinned authored role/21 constructor facts changed")
            require(type(role["groupSlot"]) is int and type(role["roleSlot"]) is int,
                    "Integer authored role tuple required")
    require(sum(len(group["roles"]) for group in value["groups"]) == 140,
            "Complete original140 authored roles required")
    return value


def validate_projection(value: Any, *, group: dict[str, Any], source_group: dict[str, Any],
                        run_id: str) -> dict[str, Any]:
    original = group["originalGroup"]
    closed(value, {"schemaVersion", "kind", "namespace", "scope", "runId", "slot", "originalKey",
                   "platform", "authoredGroupSha256", "roles", "failure", *ORIGIN_GATES})
    require(type(value["schemaVersion"]) is int and value["schemaVersion"] == 1 and
            value["kind"] == "historical-docs-original-role-authored-case-group-v1" and
            value["namespace"] == NAMESPACE and value["scope"] == SCOPE and value["runId"] == run_id and
            type(value["slot"]) is int and value["slot"] == original["slot"] and
            value["originalKey"] == original["originalKey"] and value["platform"] == "flutter" and
            value["authoredGroupSha256"] == value_sha256(group) and type(value["roles"]) is list and
            len(value["roles"]) == len(group["roles"]) and
            (value["failure"] is None or type(value["failure"]) is str and value["failure"].strip()) and
            all(value[gate] is False for gate in ORIGIN_GATES), "Authored group projection changed")
    require(source_group["failure"] is None and
            all(source["status"] == "accepted" for source in source_group["roles"]),
            "Retained accepted source group required")
    ended = failed = False
    for index, result in enumerate(value["roles"]):
        role = group["roles"][index]
        closed(result, {"roleSlot", "sourceRole", "requestSha256", "declarationSha256", "authoredCaseSha256",
                        "status", "projectionLiteral", "failure", *ORIGIN_GATES})
        require(type(result["roleSlot"]) is int and
                all(result[key] == role[key] for key in ["roleSlot", "sourceRole", "requestSha256",
                    "declarationSha256", "authoredCaseSha256"]) and
                result["status"] in {"not-attempted", "completed", "failed"} and
                (result["failure"] is None or type(result["failure"]) is str and result["failure"].strip()) and
                all(result[gate] is False for gate in ORIGIN_GATES), "Authored role outcome changed")
        literal = result["projectionLiteral"]
        require(literal is None or type(literal) is str and literal, "Literal role projection required")
        if literal is not None:
            source = source_group["roles"][index]
            history = source["history"]
            require(type(history) is dict and history["status"] == "accepted" and
                    value_sha256(decode(source["sourceLiteral"].encode("utf-8"))) == history["sourceRecordValueSha256"],
                    "Original accepted source literal/hash changed")
            expected = dict(schemaVersion=1, kind="historical-docs-original-role-authored-case-projection-v1",
                namespace=NAMESPACE, scope=SCOPE, runId=run_id, originalKey=role["originalKey"],
                groupSlot=role["groupSlot"], roleSlot=index, sourceRole=role["sourceRole"], platform="flutter",
                authoredCaseSha256=role["authoredCaseSha256"], requestSha256=role["requestSha256"],
                declarationSha256=role["declarationSha256"], sourceSha256=history["sourceRecordValueSha256"],
                normalEntry="NativeDocsSceneFrameMount._mount", normalSceneFactoryCalls=1,
                internalPropsFactoryCalls="unobserved", semanticDeclaration=role["semanticDeclaration"], **ORIGIN_GATES)
            actual = decode(literal.encode("utf-8"))
            require(type(actual) is dict and all(type(actual.get(key)) is int for key in
                    ["schemaVersion", "groupSlot", "roleSlot", "normalSceneFactoryCalls"]),
                    "Integer authored projection selectors required")
            _same(actual, expected, "Actual authored role projection changed")
        if result["status"] == "completed":
            require(not ended and literal is not None and result["failure"] is None,
                    "Authored completed prefix changed")
        elif result["status"] == "failed":
            require(not ended and not failed and result["failure"] is not None, "Authored failed role changed")
            failed = True
        else:
            require(literal is None and result["failure"] is None, "Unattempted authored role gained data")
        if result["status"] != "completed": ended = True
    require((value["failure"] is not None) == ended, "Authored partial failure must remain explicit")
    return value
