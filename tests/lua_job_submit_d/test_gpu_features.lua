-- SPDX-FileCopyrightText: Copyright (c) 2024-2025 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
-- SPDX-License-Identifier: Apache-2.0

local gpu_features = require("lua_job_submit_d.available.gpu_features")

-- Mock Slurm globals for unit testing
_G.slurm = {
    log_user = function(...) end,
    ESLURM_ACCOUNTING_POLICY = -123,
    SUCCESS = 0,
}

local function job(account, nodes)
    return { account = account, max_nodes = nodes, features = "gsp=on" }
end

-- Default configured account is allowed to exceed 16 nodes with GSP.
assert(gpu_features.slurm_job_submit(job("admin", 32), {}, 0) == slurm.SUCCESS)

-- Additional entries in the configured set are honored.
gpu_features._GPU_F_GSP_ACCOUNTS["testacct"] = true
assert(gpu_features.slurm_job_submit(job("testacct", 32), {}, 0) == slurm.SUCCESS)

