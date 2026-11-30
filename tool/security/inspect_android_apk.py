#!/usr/bin/env python3
"""Static security inspection for a CI-built NetSales Android release APK."""

from __future__ import annotations

import argparse
import re
import sys
import zipfile
import xml.etree.ElementTree as ET
from pathlib import Path

ANDROID_NS = "{http://schemas.android.com/apk/res/android}"
SECRET_PATTERNS = {
    "private_key_pem": re.compile(rb"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----"),
    "aws_access_key": re.compile(rb"AKIA[0-9A-Z]{16}"),
    "github_token": re.compile(rb"gh[pousr]_[A-Za-z0-9]{30,}"),
    "stripe_secret": re.compile(rb"sk_(?:live|test)_[0-9A-Za-z]{16,}"),
}
ALLOWED_EXPORTED_COMPONENTS = {
    ".MainActivity",
    "com.smartix.netsales.MainActivity",
    "com.bbflight.background_downloader.UIDTJobService",
}


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--apk", required=True, type=Path)
    parser.add_argument("--manifest", required=True, type=Path)
    parser.add_argument("--certificate-report", required=True, type=Path)
    parser.add_argument("--dex-packages", required=True, type=Path)
    parser.add_argument("--mapping", type=Path)
    parser.add_argument("--decompiled-dir", type=Path)
    parser.add_argument("--jadx-exit-status", type=int, default=0)
    parser.add_argument("--dart-symbols-dir", type=Path)
    parser.add_argument("--report", required=True, type=Path)
    args = parser.parse_args()

    if not args.apk.is_file():
        raise SystemExit(f"APK not found: {args.apk}")

    root = ET.parse(args.manifest).getroot()
    application = root.find("application")
    if application is None:
        raise SystemExit("Merged APK manifest has no application element.")

    package_name = root.get("package", "unknown")
    debuggable = application.get(ANDROID_NS + "debuggable", "false").lower() == "true"
    allow_backup = application.get(ANDROID_NS + "allowBackup", "true").lower() == "true"
    cleartext = application.get(ANDROID_NS + "usesCleartextTraffic", "false").lower() == "true"

    exported: list[tuple[str, str, str]] = []
    for tag in ("activity", "activity-alias", "service", "receiver", "provider"):
        for component in application.findall(tag):
            if component.get(ANDROID_NS + "exported", "false").lower() != "true":
                continue
            name = component.get(ANDROID_NS + "name", "unknown")
            permission = component.get(ANDROID_NS + "permission", "")
            exported.append((tag, name, permission))

    unexpected_exported = [
        (tag, name, permission)
        for tag, name, permission in exported
        if name not in ALLOWED_EXPORTED_COMPONENTS and not permission
    ]

    findings: list[str] = []
    if debuggable:
        findings.append("Release APK is debuggable.")
    if allow_backup:
        findings.append("Application backup is enabled or not explicitly disabled.")
    if cleartext:
        findings.append("Cleartext traffic is enabled.")
    if unexpected_exported:
        findings.append(
            "Unprotected exported components: "
            + ", ".join(f"{tag}:{name}" for tag, name, _ in unexpected_exported)
        )

    secret_hits: list[str] = []
    with zipfile.ZipFile(args.apk) as archive:
        inspected_payloads = [
            name for name in archive.namelist()
            if re.fullmatch(r"classes(?:[0-9]+)?\.dex", name)
            or name.endswith("/libapp.so")
        ]
        dex_names = [name for name in inspected_payloads if name.endswith(".dex")]
        for payload_name in inspected_payloads:
            payload = archive.read(payload_name)
            for label, pattern in SECRET_PATTERNS.items():
                if pattern.search(payload):
                    secret_hits.append(f"{label} in {payload_name}")

    decompiled_java: list[Path] = []
    decompilation_candidates: list[str] = []
    review_patterns = {
        "custom TLS trust/hostname code": re.compile(
            r"X509TrustManager|HostnameVerifier|setHostnameVerifier|"
            r"setSSLSocketFactory|checkServerTrusted|onReceivedSslError"
        ),
        "WebView SSL proceed call": re.compile(r"\.proceed\s*\("),
    }
    if args.decompiled_dir and args.decompiled_dir.is_dir():
        decompiled_java = list(args.decompiled_dir.rglob("*.java"))
        for source in decompiled_java:
            try:
                source_text = source.read_text(errors="replace")
            except OSError:
                continue
            for label, pattern in review_patterns.items():
                for match in pattern.finditer(source_text):
                    line = source_text.count("\n", 0, match.start()) + 1
                    decompilation_candidates.append(
                        f"{label}: {source.relative_to(args.decompiled_dir)}:{line}"
                    )

    if args.decompiled_dir and args.decompiled_dir.is_dir():
        for source in args.decompiled_dir.rglob("*.java"):
            try:
                source_bytes = source.read_bytes()
            except OSError:
                continue
            for label, pattern in SECRET_PATTERNS.items():
                if pattern.search(source_bytes):
                    secret_hits.append(
                        f"{label} in decompiled/{source.relative_to(args.decompiled_dir)}"
                    )

    if secret_hits:
        findings.append("Potential embedded secrets detected: " + ", ".join(secret_hits))

    mapping_present = bool(args.mapping and args.mapping.is_file())
    dart_symbol_files = (
        list(args.dart_symbols_dir.glob("*.symbols"))
        if args.dart_symbols_dir and args.dart_symbols_dir.is_dir()
        else []
    )
    exported_text = "\n".join(
        f"- {tag}: {name} (permission: {permission or 'none'})"
        for tag, name, permission in exported
    ) or "- None"

    certificate = args.certificate_report.read_text(errors="replace")
    dex_packages = args.dex_packages.read_text(errors="replace")
    report = [
        "# NetSales Android Release APK — Static Security Inspection",
        "",
        f"- APK: {args.apk.name}",
        f"- Package: {package_name}",
        f"- APK size: {args.apk.stat().st_size} bytes",
        f"- Debuggable: {debuggable}",
        f"- Allow backup: {allow_backup}",
        f"- Cleartext traffic: {cleartext}",
        f"- R8 mapping file present: {mapping_present}",
        f"- Dart obfuscation symbol files present: {len(dart_symbol_files)}",
        f"- DEX files inspected: {len(dex_names)}",
        f"- JADX exit status: {args.jadx_exit_status}",
        f"- JADX Java files decompiled: {len(decompiled_java)}",
        f"- Decompiled TLS/WebView review candidates: {len(decompilation_candidates)}",
        f"- Secret-pattern hits in DEX/libapp.so: {len(secret_hits)}",
        "",
        "## Exported components",
        exported_text,
        "",
        "## Signing certificate (temporary CI-only test key)",
        "The artifact is signed with an ephemeral test certificate, not the production release key.",
        certificate.strip(),
        "",
        "## DEX package inventory",
        dex_packages.strip()[:12000],
        "",
        "## Decompiled TLS/WebView review candidates",
        "\n".join(f"- {item}" for item in decompilation_candidates)
        or "- None found by the configured pattern scan.",
        "JADX decompiles Android DEX/Java code; Flutter Dart AOT logic in libapp.so is not reconstructed by JADX.",
        "",
        "## Findings",
    ]

    if findings:
        report.extend(f"- FAIL: {finding}" for finding in findings)
    else:
        report.append("- No configured static checks failed.")

    if args.jadx_exit_status != 0:
        report.append(
            "- REVIEW: JADX returned a non-zero exit status after emitting partial decompilation. "
            "Inspect jadx.log and the generated Java output; do not treat this as a complete decompilation."
        )

    if not dart_symbol_files:
        findings.append("No Dart obfuscation symbol files were produced by the release build.")

    if not mapping_present:
        report.append(
            "- REVIEW: No R8 mapping file was produced. Release-code obfuscation/minification "
            "is not enabled or did not emit a mapping file; this is not treated as a pass."
        )

    args.report.parent.mkdir(parents=True, exist_ok=True)
    args.report.write_text("\n".join(report) + "\n")

    print("\n".join(report[:24]))
    return 1 if findings else 0


if __name__ == "__main__":
    sys.exit(main())
