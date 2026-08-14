-- SPDX-FileCopyrightText: Copyright (c) 2024-2025 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
-- SPDX-License-Identifier: Apache-2.0
--
-- luacheck: std lua51
-- luacheck: allow defined top
-- luacheck: globals slurm

-- Mock Slurm globals before loading the plugin.
_G.slurm = {
	SUCCESS = 0,
	ERROR = -1,
	log_user = function(_msg) end
}

local require_gpu = dofile("lua_job_submit_d/available/require_gpu.lua")

local function assert_equals(actual, expected, msg)
	if actual ~= expected then
		error(string.format("%s: expected %s, got %s", msg, tostring(expected), tostring(actual)))
	end
end

local function test_nil_partition_no_gpu()
	local job_desc = {
		partition = nil,
		tres_per_job = false,
		tres_per_node = false,
		tres_per_socket = false,
		tres_per_task = false
	}
	local result = require_gpu.slurm_job_submit(job_desc, {}, 1000)
	assert_equals(result, slurm.ERROR, "nil partition without GPU should be rejected, not crash")
end

local function test_nil_partition_with_gpu()
	local job_desc = {
		partition = nil,
		tres_per_job = false,
		tres_per_node = "gpu:1",
		tres_per_socket = false,
		tres_per_task = false
	}
	local result = require_gpu.slurm_job_submit(job_desc, {}, 1000)
	assert_equals(result, slurm.SUCCESS, "nil partition with GPU should be accepted")
end

local function test_is_partition_exempt_nil()
	assert_equals(require_gpu.is_partition_exempt(nil), false, "nil partition should not match any exempt partition")
end

local function test_exempt_partition_still_works()
	assert_equals(require_gpu.is_partition_exempt("cpu"), true, "cpu partition should be exempt")
	assert_equals(require_gpu.is_partition_exempt("normal"), false, "normal partition should not be exempt")
end
