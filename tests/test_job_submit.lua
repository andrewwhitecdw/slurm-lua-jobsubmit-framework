-- luacheck: std lua51
-- luacheck: allow defined top
-- luacheck: globals slurm io modules_dir lua_mod_dir package

-- Test that job_submit plugin handles a failing io.popen gracefully.

local orig_slurm = rawget(_G, "slurm")
local orig_io_popen = io.popen

-- Mock the slurm global.
_G.slurm = {
    SUCCESS = 0,
    ERROR = 1,
    log_info = function(msg)
        print("[slurm.log_info] " .. msg)
    end,
}

-- Ensure plugin globals are defined before loading.
modules_dir = "/etc/slurm/lua_job_submit_d"
lua_mod_dir = ""

-- Load the plugin relative to this test script.
local source = debug.getinfo(1, "S").source:sub(2)
local test_dir = source:gsub("[^/]+$", "")
dofile(test_dir .. "../job_submit.lua")

local function run_tests()
    -- Case 1: io.popen itself returns nil (e.g. fork/resource failure).
    _G.io.popen = function(cmd)
        return nil, "mock fork failed: " .. cmd
    end

    local result = slurm_job_submit({}, {}, 0)
    assert(result == slurm.SUCCESS,
           "Expected slurm.SUCCESS when io.popen returns nil, got " .. tostring(result))

    -- Case 2: io.popen returns a handle but read yields nil.
    _G.io.popen = function(cmd)
        return {
            read = function() return nil end,
            close = function() return true end,
        }
    end

    local result2 = slurm_job_submit({}, {}, 0)
    assert(result2 == slurm.SUCCESS,
           "Expected slurm.SUCCESS when h:read returns nil, got " .. tostring(result2))
end

local ok, test_err = pcall(run_tests)
_G.slurm = orig_slurm
_G.io.popen = orig_io_popen
assert(ok, test_err)
print("test_job_submit: PASSED")
