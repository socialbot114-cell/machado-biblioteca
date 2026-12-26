#!/usr/bin/env python3
"""Inspeciona, prepara e envia uma versão iOS para a App Store (API do App Store Connect).

Operações:
  inspect  somente leitura: mostra versões, build alvo e submissões de revisão.
  prepare  cria a versão (se faltar), grava o "O que há de novo" e associa o build.
           Não envia para revisão e não fica público.
  submit   faz o prepare e envia para revisão. Exige --confirm exatamente
           "SUBMIT <versão> (<build>)" e build com processingState VALID.

Credenciais (variáveis de ambiente, nunca em arquivo do repositório):
  APPLE_API_KEY_ID, APPLE_API_ISSUER_ID e APPLE_API_KEY_PATH (caminho do .p8).
"""
import argparse
import json
import os
import plistlib
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

import jwt  # PyJWT, com cryptography

API = "https://api.appstoreconnect.apple.com"
APP_ID = "6810760794"
LOCALE = "pt-BR"
ACTIVE_STATES = {"WAITING_FOR_REVIEW", "IN_REVIEW", "PENDING_DEVELOPER_RELEASE"}
EDITABLE_STATES = {
    "PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED", "REJECTED",
    "METADATA_REJECTED", "INVALID_BINARY",
}


def token():
    key_id = os.environ["APPLE_API_KEY_ID"]
    issuer = os.environ["APPLE_API_ISSUER_ID"]
    with open(os.environ["APPLE_API_KEY_PATH"], "r", encoding="utf-8") as fh:
        private_key = fh.read()
    now = int(time.time())
    return jwt.encode(
        {"iss": issuer, "iat": now, "exp": now + 15 * 60, "aud": "appstoreconnect-v1"},
        private_key, algorithm="ES256", headers={"kid": key_id, "typ": "JWT"},
    )


def call(method, path, body=None, query=None):
    url = API + path
    if query:
        url += "?" + urllib.parse.urlencode(query)
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, method=method, headers={
        "Authorization": "Bearer " + token(), "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            raw = resp.read()
            return json.loads(raw) if raw else {}
    except urllib.error.HTTPError as err:
        detail = err.read().decode("utf-8", "replace")
        raise SystemExit(f"{method} {path} -> HTTP {err.code}\n{detail}")


def find_version(version):
    res = call("GET", f"/v1/apps/{APP_ID}/appStoreVersions", query={
        "filter[versionString]": version, "filter[platform]": "IOS", "limit": 5})
    return res["data"][0] if res["data"] else None


def find_build(version, build):
    res = call("GET", "/v1/builds", query={
        "filter[app]": APP_ID, "filter[version]": build,
        "filter[preReleaseVersion.version]": version, "limit": 5})
    return res["data"][0] if res["data"] else None


def wait_valid(version, build, minutes):
    deadline = time.time() + minutes * 60
    while True:
        found = find_build(version, build)
        state = found["attributes"]["processingState"] if found else "NOT_FOUND"
        print(f"build {version} ({build}): {state}")
        if state == "VALID":
            return found
        if state in ("FAILED", "INVALID") or time.time() > deadline:
            raise SystemExit(f"Build não ficou VALID (estado: {state}).")
        time.sleep(30)


def active_submissions():
    res = call("GET", f"/v1/apps/{APP_ID}/reviewSubmissions", query={
        "filter[platform]": "IOS", "limit": 20})
    return [s for s in res["data"]
            if s["attributes"]["state"] in ("WAITING_FOR_REVIEW", "IN_REVIEW")]


def inspect(version, build):
    versions = call("GET", f"/v1/apps/{APP_ID}/appStoreVersions", query={
        "filter[platform]": "IOS", "limit": 10})["data"]
    for item in versions:
        a = item["attributes"]
        print(f"versão {a['versionString']}: {a['appStoreState']}")
    found = find_build(version, build)
    if found:
        a = found["attributes"]
        print(f"build {version} ({build}): {a['processingState']}, expired={a.get('expired')}, "
              f"usesNonExemptEncryption={a.get('usesNonExemptEncryption')}")
    else:
        print(f"build {version} ({build}): não encontrado")
    for sub in active_submissions():
        print("revisão ativa:", sub["id"], sub["attributes"]["state"])


def prepare(version, build, whats_new, wait_minutes):
    found = wait_valid(version, build, wait_minutes)
    if found["attributes"].get("usesNonExemptEncryption") is None:
        with open("iosApp/Info.plist", "rb") as fh:
            declared = plistlib.load(fh).get("ITSAppUsesNonExemptEncryption")
        if declared is None:
            raise SystemExit("Declare ITSAppUsesNonExemptEncryption no Info.plist.")
        call("PATCH", f"/v1/builds/{found['id']}", {"data": {
            "type": "builds", "id": found["id"],
            "attributes": {"usesNonExemptEncryption": bool(declared)}}})
        print(f"usesNonExemptEncryption={bool(declared)} gravado (igual ao Info.plist)")
    existing = find_version(version)
    if existing is None:
        print(f"Criando a versão {version}")
        existing = call("POST", "/v1/appStoreVersions", {"data": {
            "type": "appStoreVersions",
            "attributes": {"versionString": version, "platform": "IOS",
                           "releaseType": "AFTER_APPROVAL"},
            "relationships": {"app": {"data": {"type": "apps", "id": APP_ID}}}}})["data"]
    state = existing["attributes"]["appStoreState"]
    if state not in EDITABLE_STATES:
        raise SystemExit(f"A versão {version} está em {state} e não pode ser editada.")
    vid = existing["id"]

    locs = call("GET", f"/v1/appStoreVersions/{vid}/appStoreVersionLocalizations")["data"]
    loc = next((x for x in locs if x["attributes"]["locale"] == LOCALE), None)
    if loc is None:
        raise SystemExit(f"Localização {LOCALE} não existe na versão {vid}. Crie no App Store Connect.")
    call("PATCH", f"/v1/appStoreVersionLocalizations/{loc['id']}", {"data": {
        "type": "appStoreVersionLocalizations", "id": loc["id"],
        "attributes": {"whatsNew": whats_new}}})
    print("whatsNew gravado")

    call("PATCH", f"/v1/appStoreVersions/{vid}/relationships/build",
         {"data": {"type": "builds", "id": found["id"]}})
    print(f"build {build} associado à versão {version}")
    return vid


def submit(version_id):
    others = active_submissions()
    if others:
        raise SystemExit("Outra revisão está ativa: " + ", ".join(s["id"] for s in others))
    drafts = call("GET", f"/v1/apps/{APP_ID}/reviewSubmissions", query={
        "filter[platform]": "IOS", "filter[state]": "READY_FOR_REVIEW", "limit": 5})["data"]
    sub = drafts[0] if drafts else call("POST", "/v1/reviewSubmissions", {"data": {
        "type": "reviewSubmissions", "attributes": {"platform": "IOS"},
        "relationships": {"app": {"data": {"type": "apps", "id": APP_ID}}}}})["data"]
    call("POST", "/v1/reviewSubmissionItems", {"data": {
        "type": "reviewSubmissionItems",
        "relationships": {
            "reviewSubmission": {"data": {"type": "reviewSubmissions", "id": sub["id"]}},
            "appStoreVersion": {"data": {"type": "appStoreVersions", "id": version_id}}}}})
    done = call("PATCH", f"/v1/reviewSubmissions/{sub['id']}", {"data": {
        "type": "reviewSubmissions", "id": sub["id"], "attributes": {"submitted": True}}})
    print("submitted_for_review:", done["data"]["attributes"]["state"])


def main():
    p = argparse.ArgumentParser()
    p.add_argument("operation", choices=["inspect", "prepare", "submit"])
    p.add_argument("--version", required=True)
    p.add_argument("--build", required=True)
    p.add_argument("--whats-new-file", default="store/whats_new_1.6.0_pt-BR.txt")
    p.add_argument("--confirm", default="")
    p.add_argument("--wait-minutes", type=int, default=30)
    args = p.parse_args()

    if args.operation == "inspect":
        inspect(args.version, args.build)
        return
    if args.operation == "submit":
        expected = f"SUBMIT {args.version} ({args.build})"
        if args.confirm != expected:
            raise SystemExit(f"Confirmação inválida. Esperado exatamente: {expected}")
    with open(args.whats_new_file, "r", encoding="utf-8") as fh:
        whats_new = fh.read().strip()
    if not whats_new or len(whats_new) > 4000:
        raise SystemExit("whatsNew vazio ou acima de 4000 caracteres.")
    version_id = prepare(args.version, args.build, whats_new, args.wait_minutes)
    if args.operation == "submit":
        submit(version_id)


if __name__ == "__main__":
    sys.exit(main())
