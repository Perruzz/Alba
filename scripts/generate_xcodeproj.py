#!/usr/bin/env python3
"""Generatore deterministico di Alba.xcodeproj (objectVersion = 56)."""

import argparse
import hashlib
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PROJECT_DIR = ROOT / "Alba.xcodeproj"
SCHEMES_DIR = PROJECT_DIR / "xcshareddata" / "xcschemes"

APP_DIR = ROOT / "Alba"
TESTS_DIR = ROOT / "AlbaTests"
DEFAULT_TEAM = os.environ.get("ALBA_DEVELOPMENT_TEAM", "P859VB24N4")
DEFAULT_BUNDLE_ID = os.environ.get("ALBA_BUNDLE_ID", "com.perruzz.alba")


def make_id(seed: str) -> str:
    return hashlib.md5(seed.encode("utf-8")).hexdigest()[:24].upper()


def collect_files(base: Path):
    swift_files = []
    other_files = []
    for p in sorted(base.rglob("*")):
        if any(part.endswith(".xcassets") for part in p.parts):
            if p.is_dir() and p.name.endswith(".xcassets"):
                other_files.append(p)
            continue
        if p.is_file():
            if p.suffix == ".swift":
                swift_files.append(p)
            elif p.name == "Info.plist" or p.suffix == ".entitlements":
                other_files.append(p)
    return swift_files, other_files


def file_type_for(path: Path) -> str:
    if path.suffix == ".swift":
        return "sourcecode.swift"
    if path.name == "Assets.xcassets":
        return "folder.assetcatalog"
    if path.suffix == ".plist":
        return "text.plist.xml"
    if path.suffix == ".entitlements":
        return "text.plist.entitlements"
    return "text"


def build_group_tree(base: Path, files):
    """Restituisce mappa dir_rel -> {subdirs: set, files: list[Path]}."""
    tree = {}

    def ensure_dir(rel: Path):
        if rel not in tree:
            tree[rel] = {"subdirs": set(), "files": []}
        if rel != Path(".") and rel.parent not in tree:
            ensure_dir(rel.parent)
        if rel != Path("."):
            tree[rel.parent]["subdirs"].add(rel)

    ensure_dir(Path("."))
    for f in files:
        rel = f.relative_to(base)
        parent = rel.parent
        ensure_dir(parent)
        tree[parent]["files"].append(f)
    return tree


def main():
    parser = argparse.ArgumentParser(description="Genera Alba.xcodeproj")
    parser.add_argument("--team", default=DEFAULT_TEAM, help="Apple DEVELOPMENT_TEAM ID")
    parser.add_argument("--bundle-id", default=DEFAULT_BUNDLE_ID, help="App PRODUCT_BUNDLE_IDENTIFIER")
    args = parser.parse_args()
    dev_team = args.team
    bundle_id = args.bundle_id

    PROJECT_DIR.mkdir(parents=True, exist_ok=True)
    SCHEMES_DIR.mkdir(parents=True, exist_ok=True)

    app_swift, app_other = collect_files(APP_DIR)
    test_swift, test_other = collect_files(TESTS_DIR) if TESTS_DIR.exists() else ([], [])

    all_app_files = app_swift + app_other
    all_test_files = test_swift + test_other

    # IDs principali
    ids = {
        "project": make_id("project"),
        "mainGroup": make_id("mainGroup"),
        "productsGroup": make_id("productsGroup"),
        "appGroup": make_id("group:Alba"),
        "testsGroup": make_id("group:AlbaTests"),
        "appTarget": make_id("target:Alba"),
        "testsTarget": make_id("target:AlbaTests"),
        "appProduct": make_id("product:Alba.app"),
        "testsProduct": make_id("product:AlbaTests.xctest"),
        "appSourcesPhase": make_id("phase:Alba:sources"),
        "appFrameworksPhase": make_id("phase:Alba:frameworks"),
        "appResourcesPhase": make_id("phase:Alba:resources"),
        "testsSourcesPhase": make_id("phase:AlbaTests:sources"),
        "testsFrameworksPhase": make_id("phase:AlbaTests:frameworks"),
        "testsResourcesPhase": make_id("phase:AlbaTests:resources"),
        "projConfigList": make_id("configList:project"),
        "appConfigList": make_id("configList:Alba"),
        "testsConfigList": make_id("configList:AlbaTests"),
        "projDebug": make_id("config:project:Debug"),
        "projRelease": make_id("config:project:Release"),
        "appDebug": make_id("config:Alba:Debug"),
        "appRelease": make_id("config:Alba:Release"),
        "testsDebug": make_id("config:AlbaTests:Debug"),
        "testsRelease": make_id("config:AlbaTests:Release"),
        "targetDep": make_id("dep:AlbaTests->Alba"),
        "containerProxy": make_id("proxy:AlbaTests->Alba"),
    }

    file_refs = []
    build_files = []
    app_source_bf_ids = []
    app_resource_bf_ids = []
    test_source_bf_ids = []

    file_id_map = {}

    for f in all_app_files + all_test_files:
        rel_root = f.relative_to(ROOT).as_posix()
        fid = make_id(f"fileref:{rel_root}")
        file_id_map[f] = fid
        ftype = file_type_for(f)
        file_refs.append(
            f'\t\t{fid} /* {f.name} */ = {{isa = PBXFileReference; lastKnownFileType = {ftype}; path = "{f.name}"; sourceTree = "<group>"; }};'
        )

    for f in app_swift:
        rel_root = f.relative_to(ROOT).as_posix()
        bfid = make_id(f"buildfile:app:{rel_root}")
        app_source_bf_ids.append((bfid, f.name))
        build_files.append(
            f'\t\t{bfid} /* {f.name} in Sources */ = {{isa = PBXBuildFile; fileRef = {file_id_map[f]} /* {f.name} */; }};'
        )

    for f in app_other:
        if f.name == "Assets.xcassets":
            rel_root = f.relative_to(ROOT).as_posix()
            bfid = make_id(f"buildfile:app:{rel_root}")
            app_resource_bf_ids.append((bfid, f.name))
            build_files.append(
                f'\t\t{bfid} /* {f.name} in Resources */ = {{isa = PBXBuildFile; fileRef = {file_id_map[f]} /* {f.name} */; }};'
            )

    for f in test_swift:
        rel_root = f.relative_to(ROOT).as_posix()
        bfid = make_id(f"buildfile:tests:{rel_root}")
        test_source_bf_ids.append((bfid, f.name))
        build_files.append(
            f'\t\t{bfid} /* {f.name} in Sources */ = {{isa = PBXBuildFile; fileRef = {file_id_map[f]} /* {f.name} */; }};'
        )

    # Groups
    groups_section = []

    def emit_group_tree(prefix: str, base: Path, files, root_gid: str, root_path: str):
        tree = build_group_tree(base, files)
        for rel_dir in sorted(tree.keys(), key=lambda p: p.as_posix()):
            gid = root_gid if rel_dir == Path(".") else make_id(f"group:{prefix}/{rel_dir.as_posix()}")
            name_comment = prefix if rel_dir == Path(".") else rel_dir.name
            path_val = root_path if rel_dir == Path(".") else rel_dir.name
            children = []
            for sub in sorted(tree[rel_dir]["subdirs"], key=lambda p: p.name):
                sub_id = make_id(f"group:{prefix}/{sub.as_posix()}")
                children.append(f"\t\t\t\t{sub_id} /* {sub.name} */,")
            for f in sorted(tree[rel_dir]["files"], key=lambda p: p.name):
                children.append(f"\t\t\t\t{file_id_map[f]} /* {f.name} */,")
            children_str = "\n".join(children)
            groups_section.append(
                f"""\t\t{gid} /* {name_comment} */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
{children_str}
\t\t\t);
\t\t\tpath = "{path_val}";
\t\t\tsourceTree = "<group>";
\t\t}};"""
            )

    emit_group_tree("Alba", APP_DIR, all_app_files, ids["appGroup"], "Alba")
    emit_group_tree("AlbaTests", TESTS_DIR, all_test_files, ids["testsGroup"], "AlbaTests")

    app_resources_entries = "\n".join(
        f"\t\t\t\t{bfid} /* {name} in Resources */," for bfid, name in app_resource_bf_ids
    )
    app_sources_entries = "\n".join(
        f"\t\t\t\t{bfid} /* {name} in Sources */," for bfid, name in app_source_bf_ids
    )
    test_sources_entries = "\n".join(
        f"\t\t\t\t{bfid} /* {name} in Sources */," for bfid, name in test_source_bf_ids
    )

    pbxproj = f"""// !$*UTF8*$!
{{
\tarchiveVersion = 1;
\tclasses = {{
\t}};
\tobjectVersion = 56;
\tobjects = {{

/* Begin PBXBuildFile section */
{chr(10).join(build_files)}
/* End PBXBuildFile section */

/* Begin PBXContainerItemProxy section */
\t\t{ids['containerProxy']} /* PBXContainerItemProxy */ = {{
\t\t\tisa = PBXContainerItemProxy;
\t\t\tcontainerPortal = {ids['project']} /* Project object */;
\t\t\tproxyType = 1;
\t\t\tremoteGlobalIDString = {ids['appTarget']};
\t\t\tremoteInfo = Alba;
\t\t}};
/* End PBXContainerItemProxy section */

/* Begin PBXFileReference section */
\t\t{ids['appProduct']} /* Alba.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = Alba.app; sourceTree = BUILT_PRODUCTS_DIR; }};
\t\t{ids['testsProduct']} /* AlbaTests.xctest */ = {{isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = AlbaTests.xctest; sourceTree = BUILT_PRODUCTS_DIR; }};
{chr(10).join(file_refs)}
/* End PBXFileReference section */

/* Begin PBXFrameworksBuildPhase section */
\t\t{ids['appFrameworksPhase']} /* Frameworks */ = {{
\t\t\tisa = PBXFrameworksBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
\t\t{ids['testsFrameworksPhase']} /* Frameworks */ = {{
\t\t\tisa = PBXFrameworksBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
/* End PBXFrameworksBuildPhase section */

/* Begin PBXGroup section */
\t\t{ids['mainGroup']} = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\t{ids['appGroup']} /* Alba */,
\t\t\t\t{ids['testsGroup']} /* AlbaTests */,
\t\t\t\t{ids['productsGroup']} /* Products */,
\t\t\t);
\t\t\tsourceTree = "<group>";
\t\t}};
\t\t{ids['productsGroup']} /* Products */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\t{ids['appProduct']} /* Alba.app */,
\t\t\t\t{ids['testsProduct']} /* AlbaTests.xctest */,
\t\t\t);
\t\t\tname = Products;
\t\t\tsourceTree = "<group>";
\t\t}};
{chr(10).join(groups_section)}
/* End PBXGroup section */

/* Begin PBXNativeTarget section */
\t\t{ids['appTarget']} /* Alba */ = {{
\t\t\tisa = PBXNativeTarget;
\t\t\tbuildConfigurationList = {ids['appConfigList']} /* Build configuration list for PBXNativeTarget "Alba" */;
\t\t\tbuildPhases = (
\t\t\t\t{ids['appSourcesPhase']} /* Sources */,
\t\t\t\t{ids['appFrameworksPhase']} /* Frameworks */,
\t\t\t\t{ids['appResourcesPhase']} /* Resources */,
\t\t\t);
\t\t\tbuildRules = (
\t\t\t);
\t\t\tdependencies = (
\t\t\t);
\t\t\tname = Alba;
\t\t\tproductName = Alba;
\t\t\tproductReference = {ids['appProduct']} /* Alba.app */;
\t\t\tproductType = "com.apple.product-type.application";
\t\t}};
\t\t{ids['testsTarget']} /* AlbaTests */ = {{
\t\t\tisa = PBXNativeTarget;
\t\t\tbuildConfigurationList = {ids['testsConfigList']} /* Build configuration list for PBXNativeTarget "AlbaTests" */;
\t\t\tbuildPhases = (
\t\t\t\t{ids['testsSourcesPhase']} /* Sources */,
\t\t\t\t{ids['testsFrameworksPhase']} /* Frameworks */,
\t\t\t\t{ids['testsResourcesPhase']} /* Resources */,
\t\t\t);
\t\t\tbuildRules = (
\t\t\t);
\t\t\tdependencies = (
\t\t\t\t{ids['targetDep']} /* PBXTargetDependency */,
\t\t\t);
\t\t\tname = AlbaTests;
\t\t\tproductName = AlbaTests;
\t\t\tproductReference = {ids['testsProduct']} /* AlbaTests.xctest */;
\t\t\tproductType = "com.apple.product-type.bundle.unit-test";
\t\t}};
/* End PBXNativeTarget section */

/* Begin PBXProject section */
\t\t{ids['project']} /* Project object */ = {{
\t\t\tisa = PBXProject;
\t\t\tattributes = {{
\t\t\t\tBuildIndependentTargetsInParallel = 1;
\t\t\t\tLastSwiftUpdateCheck = 1600;
\t\t\t\tLastUpgradeCheck = 1600;
\t\t\t\tTargetAttributes = {{
\t\t\t\t\t{ids['appTarget']} = {{
\t\t\t\t\t\tCreatedOnToolsVersion = 16.0;
\t\t\t\t\t}};
\t\t\t\t\t{ids['testsTarget']} = {{
\t\t\t\t\t\tCreatedOnToolsVersion = 16.0;
\t\t\t\t\t\tTestTargetID = {ids['appTarget']};
\t\t\t\t\t}};
\t\t\t\t}};
\t\t\t}};
\t\t\tbuildConfigurationList = {ids['projConfigList']} /* Build configuration list for PBXProject "Alba" */;
\t\t\tcompatibilityVersion = "Xcode 14.0";
\t\t\tdevelopmentRegion = it;
\t\t\thasScannedForEncodings = 0;
\t\t\tknownRegions = (
\t\t\t\tit,
\t\t\t\tBase,
\t\t\t);
\t\t\tmainGroup = {ids['mainGroup']};
\t\t\tproductRefGroup = {ids['productsGroup']} /* Products */;
\t\t\tprojectDirPath = "";
\t\t\tprojectRoot = "";
\t\t\ttargets = (
\t\t\t\t{ids['appTarget']} /* Alba */,
\t\t\t\t{ids['testsTarget']} /* AlbaTests */,
\t\t\t);
\t\t}};
/* End PBXProject section */

/* Begin PBXResourcesBuildPhase section */
\t\t{ids['appResourcesPhase']} /* Resources */ = {{
\t\t\tisa = PBXResourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
{app_resources_entries}
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
\t\t{ids['testsResourcesPhase']} /* Resources */ = {{
\t\t\tisa = PBXResourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
/* End PBXResourcesBuildPhase section */

/* Begin PBXSourcesBuildPhase section */
\t\t{ids['appSourcesPhase']} /* Sources */ = {{
\t\t\tisa = PBXSourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
{app_sources_entries}
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
\t\t{ids['testsSourcesPhase']} /* Sources */ = {{
\t\t\tisa = PBXSourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
{test_sources_entries}
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
/* End PBXSourcesBuildPhase section */

/* Begin PBXTargetDependency section */
\t\t{ids['targetDep']} /* PBXTargetDependency */ = {{
\t\t\tisa = PBXTargetDependency;
\t\t\ttarget = {ids['appTarget']} /* Alba */;
\t\t\ttargetProxy = {ids['containerProxy']} /* PBXContainerItemProxy */;
\t\t}};
/* End PBXTargetDependency section */

/* Begin XCBuildConfiguration section */
\t\t{ids['projDebug']} /* Debug */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;
\t\t\t\tCLANG_ENABLE_MODULES = YES;
\t\t\t\tCLANG_ENABLE_OBJC_ARC = YES;
\t\t\t\tCOPY_PHASE_STRIP = NO;
\t\t\t\tDEBUG_INFORMATION_FORMAT = dwarf;
\t\t\t\tENABLE_TESTABILITY = YES;
\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.0;
\t\t\t\tONLY_ACTIVE_ARCH = YES;
\t\t\t\tSDKROOT = iphoneos;
\t\t\t\tSUPPORTED_PLATFORMS = "iphoneos iphonesimulator";
\t\t\t\tSWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG";
\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = "-Onone";
\t\t\t\tSWIFT_VERSION = 5.0;
\t\t\t\tTARGETED_DEVICE_FAMILY = 1;
\t\t\t}};
\t\t\tname = Debug;
\t\t}};
\t\t{ids['projRelease']} /* Release */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;
\t\t\t\tCLANG_ENABLE_MODULES = YES;
\t\t\t\tCLANG_ENABLE_OBJC_ARC = YES;
\t\t\t\tCOPY_PHASE_STRIP = NO;
\t\t\t\tDEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";
\t\t\t\tENABLE_NS_ASSERTIONS = NO;
\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.0;
\t\t\t\tSDKROOT = iphoneos;
\t\t\t\tSUPPORTED_PLATFORMS = "iphoneos iphonesimulator";
\t\t\t\tSWIFT_COMPILATION_MODE = wholemodule;
\t\t\t\tSWIFT_VERSION = 5.0;
\t\t\t\tTARGETED_DEVICE_FAMILY = 1;
\t\t\t\tVALIDATE_PRODUCT = YES;
\t\t\t}};
\t\t\tname = Release;
\t\t}};
\t\t{ids['appDebug']} /* Debug */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tAD_HOC_CODE_SIGNING_ALLOWED = YES;
\t\t\t\tASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;
\t\t\t\tASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;
\t\t\t\t"CODE_SIGN_ENTITLEMENTS[sdk=iphoneos*]" = Alba/Alba.entitlements;
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tCURRENT_PROJECT_VERSION = 1;
\t\t\t\tDEVELOPMENT_TEAM = {dev_team};
\t\t\t\tGENERATE_INFOPLIST_FILE = NO;
\t\t\t\tINFOPLIST_FILE = Alba/Info.plist;
\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (
\t\t\t\t\t"$(inherited)",
\t\t\t\t\t"@executable_path/Frameworks",
\t\t\t\t);
\t\t\t\tMARKETING_VERSION = 1.0.0;
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = {bundle_id};
\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";
\t\t\t\tSWIFT_EMIT_LOC_STRINGS = YES;
\t\t\t}};
\t\t\tname = Debug;
\t\t}};
\t\t{ids['appRelease']} /* Release */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tAD_HOC_CODE_SIGNING_ALLOWED = YES;
\t\t\t\tASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;
\t\t\t\tASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;
\t\t\t\t"CODE_SIGN_ENTITLEMENTS[sdk=iphoneos*]" = Alba/Alba.entitlements;
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tCURRENT_PROJECT_VERSION = 1;
\t\t\t\tDEVELOPMENT_TEAM = {dev_team};
\t\t\t\tGENERATE_INFOPLIST_FILE = NO;
\t\t\t\tINFOPLIST_FILE = Alba/Info.plist;
\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (
\t\t\t\t\t"$(inherited)",
\t\t\t\t\t"@executable_path/Frameworks",
\t\t\t\t);
\t\t\t\tMARKETING_VERSION = 1.0.0;
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = {bundle_id};
\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";
\t\t\t\tSWIFT_EMIT_LOC_STRINGS = YES;
\t\t\t}};
\t\t\tname = Release;
\t\t}};
\t\t{ids['testsDebug']} /* Debug */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tBUNDLE_LOADER = "$(TEST_HOST)";
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tCURRENT_PROJECT_VERSION = 1;
\t\t\t\tDEVELOPMENT_TEAM = {dev_team};
\t\t\t\tGENERATE_INFOPLIST_FILE = YES;
\t\t\t\tMARKETING_VERSION = 1.0.0;
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = {bundle_id}.tests;
\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";
\t\t\t\tTEST_HOST = "$(BUILT_PRODUCTS_DIR)/Alba.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/Alba";
\t\t\t}};
\t\t\tname = Debug;
\t\t}};
\t\t{ids['testsRelease']} /* Release */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tBUNDLE_LOADER = "$(TEST_HOST)";
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tCURRENT_PROJECT_VERSION = 1;
\t\t\t\tDEVELOPMENT_TEAM = {dev_team};
\t\t\t\tGENERATE_INFOPLIST_FILE = YES;
\t\t\t\tMARKETING_VERSION = 1.0.0;
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = {bundle_id}.tests;
\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";
\t\t\t\tTEST_HOST = "$(BUILT_PRODUCTS_DIR)/Alba.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/Alba";
\t\t\t}};
\t\t\tname = Release;
\t\t}};
/* End XCBuildConfiguration section */

/* Begin XCConfigurationList section */
\t\t{ids['projConfigList']} /* Build configuration list for PBXProject "Alba" */ = {{
\t\t\tisa = XCConfigurationList;
\t\t\tbuildConfigurations = (
\t\t\t\t{ids['projDebug']} /* Debug */,
\t\t\t\t{ids['projRelease']} /* Release */,
\t\t\t);
\t\t\tdefaultConfigurationIsVisible = 0;
\t\t\tdefaultConfigurationName = Release;
\t\t}};
\t\t{ids['appConfigList']} /* Build configuration list for PBXNativeTarget "Alba" */ = {{
\t\t\tisa = XCConfigurationList;
\t\t\tbuildConfigurations = (
\t\t\t\t{ids['appDebug']} /* Debug */,
\t\t\t\t{ids['appRelease']} /* Release */,
\t\t\t);
\t\t\tdefaultConfigurationIsVisible = 0;
\t\t\tdefaultConfigurationName = Release;
\t\t}};
\t\t{ids['testsConfigList']} /* Build configuration list for PBXNativeTarget "AlbaTests" */ = {{
\t\t\tisa = XCConfigurationList;
\t\t\tbuildConfigurations = (
\t\t\t\t{ids['testsDebug']} /* Debug */,
\t\t\t\t{ids['testsRelease']} /* Release */,
\t\t\t);
\t\t\tdefaultConfigurationIsVisible = 0;
\t\t\tdefaultConfigurationName = Release;
\t\t}};
/* End XCConfigurationList section */
\t}};
\trootObject = {ids['project']} /* Project object */;
}}
"""

    (PROJECT_DIR / "project.pbxproj").write_text(pbxproj, encoding="utf-8")

    xcscheme = f"""<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1600"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{ids['appTarget']}"
               BuildableName = "Alba.app"
               BlueprintName = "Alba"
               ReferencedContainer = "container:Alba.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      shouldUseLaunchSchemeArgsEnv = "YES">
      <Testables>
         <TestableReference
            skipped = "NO">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{ids['testsTarget']}"
               BuildableName = "AlbaTests.xctest"
               BlueprintName = "AlbaTests"
               ReferencedContainer = "container:Alba.xcodeproj">
            </BuildableReference>
         </TestableReference>
      </Testables>
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{ids['appTarget']}"
            BuildableName = "Alba.app"
            BlueprintName = "Alba"
            ReferencedContainer = "container:Alba.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Release"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{ids['appTarget']}"
            BuildableName = "Alba.app"
            BlueprintName = "Alba"
            ReferencedContainer = "container:Alba.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
"""
    (SCHEMES_DIR / "Alba.xcscheme").write_text(xcscheme, encoding="utf-8")
    print(f"Generato Alba.xcodeproj: {len(app_swift)} file Swift app, {len(test_swift)} file Swift test")


if __name__ == "__main__":
    main()
