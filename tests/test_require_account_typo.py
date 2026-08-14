# SPDX-FileCopyrightText: Copyright (c) 2024-2025 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0

import pathlib


REPO_ROOT = pathlib.Path(__file__).resolve().parents[1]
LUA_FILE = REPO_ROOT / "lua_job_submit_d" / "available" / "require_account.lua"


def test_account_help_message_uses_running():
    content = LUA_FILE.read_text()
    assert "runnign" not in content, "typo 'runnign' must not appear in help message"
    assert (
        "You can get the list of accounts which you have access to running this:"
        in content
