#!/usr/bin/env python3
"""
一键：创建 GitHub 仓库 -> 推送代码 -> 触发 Actions 编译 -> 下载未签名 IPA。

用法（token 只用于本次运行，不会写入任何文件）：
    python tools/push_and_build.py <github_token>

需要的 token 权限：对仓库有读写权限即可（classic: repo + workflow；fine-grained: Contents/Workflows/Actions 读写）。
"""
import json
import os
import sys
import time
import zipfile
import urllib.request
import urllib.error
import subprocess
from pathlib import Path

API = "https://api.github.com"
REPO_NAME = "carmate"
WORKFLOW_FILE = "build-ipa.yml"
ROOT = Path(__file__).resolve().parent.parent  # CarMate/ 目录


def main() -> int:
    token = os.environ.get("GH_TOKEN") or (sys.argv[1] if len(sys.argv) > 1 else "")
    if not token:
        print("用法: python tools/push_and_build.py <github_token>")
        return 1

    def api(method: str, path: str, data=None):
        req = urllib.request.Request(
            API + path,
            method=method,
            data=json.dumps(data).encode() if data is not None else None,
            headers={
                "Authorization": f"Bearer {token}",
                "Accept": "application/vnd.github+json",
                "X-GitHub-Api-Version": "2022-11-28",
                "User-Agent": "carmate-build",
            },
        )
        with urllib.request.urlopen(req) as resp:
            raw = resp.read()
            return resp.status, (json.loads(raw) if raw else None)

    # 1. 当前用户
    _, user = api("GET", "/user")
    login = user["login"]
    print(f"[1/6] 已登录 GitHub 账号: {login}")

    # 2. 创建仓库（已存在则跳过）
    try:
        api("POST", "/user/repos", {"name": REPO_NAME, "private": False, "auto_init": False})
        print(f"[2/6] 已创建仓库 {login}/{REPO_NAME}")
    except urllib.error.HTTPError as e:
        if e.code == 422:
            print(f"[2/6] 仓库 {login}/{REPO_NAME} 已存在，直接复用")
        else:
            raise

    # 3. 推送代码
    remote = f"https://github.com/{login}/{REPO_NAME}.git"
    authed = f"https://x-access-token:{token}@github.com/{login}/{REPO_NAME}.git"
    subprocess.run(["git", "remote", "remove", "origin"], cwd=ROOT,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    subprocess.run(["git", "remote", "add", "origin", remote], cwd=ROOT, check=True)
    print("[3/6] 推送代码到 main ...")
    subprocess.run(["git", "push", "--force", authed, "HEAD:refs/heads/main"], cwd=ROOT, check=True)

    # 4. 找到本次触发的运行
    print("[4/6] 等待 GitHub Actions 启动 ...")
    run = None
    for _ in range(30):
        _, runs = api("GET", f"/repos/{login}/{REPO_NAME}/actions/runs?per_page=10")
        for r in runs.get("workflow_runs", []):
            if r["path"].endswith(WORKFLOW_FILE):
                run = r
                break
        if run:
            break
        time.sleep(4)
    if not run:
        print("未找到构建任务，请到仓库 Actions 页手动点 Run workflow")
        return 1
    run_id = run["id"]
    print(f"      任务已启动: {run['html_url']}")

    # 5. 轮询直到完成
    print("[5/6] 云端编译中（约 2~4 分钟）...")
    while True:
        _, run = api("GET", f"/repos/{login}/{REPO_NAME}/actions/runs/{run_id}")
        status, conclusion = run["status"], run["conclusion"]
        if status == "completed":
            break
        time.sleep(8)
    if conclusion != "success":
        print(f"构建失败（{conclusion}），日志: {run['html_url']}")
        return 1
    print("      编译成功")

    # 6. 下载 artifact 并解出 IPA
    _, arts = api("GET", f"/repos/{login}/{REPO_NAME}/actions/runs/{run_id}/artifacts")
    art = next((a for a in arts.get("artifacts", []) if a["name"] == "CarMate-unsigned-ipa"), None)
    if not art:
        print("未找到 artifact")
        return 1
    dist = ROOT / "dist"
    dist.mkdir(exist_ok=True)
    zip_path = dist / "CarMate-unsigned-ipa.zip"
    req = urllib.request.Request(
        f"{API}/repos/{login}/{REPO_NAME}/actions/artifacts/{art['id']}/zip",
        headers={"Authorization": f"Bearer {token}", "User-Agent": "carmate-build"},
    )
    with urllib.request.urlopen(req) as resp, open(zip_path, "wb") as fh:
        fh.write(resp.read())
    with zipfile.ZipFile(zip_path) as zf:
        zf.extractall(dist)
    zip_path.unlink(missing_ok=True)
    ipa = next(dist.rglob("*.ipa"), None)
    print(f"[6/6] 完成！IPA 位于: {ipa}")
    print("下一步：用 Sideloadly 拖入该 IPA，填 Apple ID 自签安装即可。")
    return 0


if __name__ == "__main__":
    sys.exit(main())
