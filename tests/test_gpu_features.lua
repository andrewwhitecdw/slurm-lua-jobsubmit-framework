-- Test for the GSP allow-list in gpu_features
--
-- SPDX-FileCopyrightText: Copyright (c) 2024-2025 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
-- SPDX-License-Identifier: Apache-2.0

local gpu_features = dofile("lua_job_submit_d/available/gpu_features.lua")

_G.slurm = {
    log_user = function(...) end,
    ESLURM_ACCOUNTING_POLICY = -1,
    ESLURM_ACCESS_DENIED = -2,
    SUCCESS = 0,
}

local function job(account, max_nodes, features)
    return {
        account = account,
        max_nodes = max_nodes,
        features = features,
    }
end

local function assert_equal(expected, got, msg)
    if got ~= expected then
        error(string.format("%s: expected %s, got %s", msg, expected, got))
    end
end

-- Preserve original allow-list
local original_accounts = {}
for k, v in pairs(gpu_features._GPU_F_GSP_ACCOUNTS) do
    original_accounts[k] = v
end

-- Admin remains allowed past the 16-node GSP limit.
local j = job("admin", 32, "gsp=on")
assert_equal(slurm.SUCCESS, gpu_features.slurm_job_submit(j, {}, 0), "admin / 32 nodes / gsp=on")

-- Unknown accounts are blocked past the 16-node GSP limit.
j = job("user", 32, "gsp=on")
assert_equal(slurm.ESLURM_ACCOUNTING_POLICY, gpu_features.slurm_job_submit(j, {}, 0), "user / 32 nodes / gsp=on")

-- Adding an account to the configured allow-list permits it.
gpu_features._GPU_F_GSP_ACCOUNTS["poweruser"] = true
j = job("poweruser", 32, "gsp=on")
assert_equal(slurm.SUCCESS, gpu_features.slurm_job_submit(j, {}, 0), "configured poweruser / 32 nodes / gsp=on")

-- Missing account is treated as disallowed.
j = job(nil, 32, "gsp=on")
assert_equal(slurm.ESLURM_ACCOUNTING_POLICY, gpu_features.slurm_job_submit(j, {}, 0), "nil account / 32 nodes / gsp=on")

-- The limit does not apply for 16 nodes or fewer.
j = job("user", 16, "gsp=on")
assert_equal(slurm.SUCCESS, gpu_features.slurm_job_submit(j, {}, 0), "user / 16 nodes / gsp=on")

-- Restore original allow-list
for k in pairs(gpu_features._GPU_F_GSP_ACCOUNTS) do
    gpu_features._GPU_F_GSP_ACCOUNTS[k] = nil
end
for k, v in pairs(original_accounts) do
    gpu_features._GPU_F_GSP_ACCOUNTS[k] = v
end

print("gpu_features GSP allow-list tests passed")
