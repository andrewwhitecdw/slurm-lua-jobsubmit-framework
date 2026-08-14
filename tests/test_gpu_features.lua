-- SPDX-FileCopyrightText: Copyright (c) 2024-2025 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
-- SPDX-License-Identifier: Apache-2.0
--
-- Tests for gpu_features GSP account whitelist behavior

-- Mock slurm global
_G.slurm = {
    SUCCESS = 0,
    ESLURM_ACCOUNTING_POLICY = 1,
    ESLURM_ACCESS_DENIED = 2,
    log_user = function(...) end,
}

local gpu_features = require("lua_job_submit_d.available.gpu_features")

local function job_desc(account, max_nodes, features)
    return {
        account = account,
        max_nodes = max_nodes,
        features = features,
    }
end

local function assert_submit(desc, expected, message)
    local result = gpu_features.slurm_job_submit(desc, {}, 0)
    assert(result == expected, string.format(
        "%s: expected %d, got %d", message, expected, result))
end

-- Admin account in whitelist can request GSP on >16 nodes.
assert_submit(job_desc("admin", 100, "gsp=on"), slurm.SUCCESS, "admin 100 nodes gsp=on")

-- Non-whitelisted account cannot request GSP on >16 nodes.
assert_submit(job_desc("user", 100, "gsp=on"), slurm.ESLURM_ACCOUNTING_POLICY, "user 100 nodes gsp=on")

-- Non-whitelisted account can request GSP on <=16 nodes.
assert_submit(job_desc("user", 16, "gsp=on"), slurm.SUCCESS, "user 16 nodes gsp=on")

-- Missing account cannot request GSP on >16 nodes.
assert_submit(job_desc(nil, 100, "gsp=on"), slurm.ESLURM_ACCOUNTING_POLICY, "nil account 100 nodes gsp=on")

-- Adding an account to the whitelist allows large-node GSP jobs.
local original = gpu_features._GPU_F_GSP_ACCOUNTS["poweruser"]
gpu_features._GPU_F_GSP_ACCOUNTS["poweruser"] = true
assert_submit(job_desc("poweruser", 100, "gsp=on"), slurm.SUCCESS, "poweruser 100 nodes gsp=on")
