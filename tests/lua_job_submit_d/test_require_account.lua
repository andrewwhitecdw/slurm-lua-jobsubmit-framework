-- SPDX-FileCopyrightText: Copyright (c) 2024-2025 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
-- SPDX-License-Identifier: Apache-2.0

-- luacheck: std lua51
-- luacheck: allow defined top
-- luacheck: globals slurm

-- Unit tests for require_account slurm_job_submit hook.

local require_account = dofile("lua_job_submit_d/available/require_account.lua")

-- Minimal slurm mock
_G.slurm = {
    SUCCESS = 0,
    ESLURM_INVALID_ACCOUNT = 2000,
    log_user = function() end,
}

local function assert_equal(actual, expected, msg)
    if actual ~= expected then
        error(string.format("%s: expected %s, got %s", msg, tostring(expected), tostring(actual)))
    end
end

-- Nil job_desc must not raise and must return the invalid-account code.
local rc = require_account.slurm_job_submit(nil, nil, 0)
assert_equal(rc, slurm.ESLURM_INVALID_ACCOUNT, "nil job_desc")

-- Missing account field must return the invalid-account code.
rc = require_account.slurm_job_submit({}, nil, 0)
assert_equal(rc, slurm.ESLURM_INVALID_ACCOUNT, "missing account")

-- Populated account field must succeed.
rc = require_account.slurm_job_submit({ account = "test_acct" }, nil, 0)
assert_equal(rc, slurm.SUCCESS, "valid account")
