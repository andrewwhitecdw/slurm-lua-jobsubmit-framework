-- Test that the modify path tolerates modules which only implement
-- slurm_job_submit and do not define slurm_job_modify.

local tmp_dir = os.getenv("TMPDIR") or "/tmp"
local test_modules_dir = tmp_dir .. "/lua_job_submit_test_" .. tostring(os.time())
os.execute("mkdir -p " .. test_modules_dir)

-- Create a module that only implements slurm_job_submit.
local f = io.open(test_modules_dir .. "/only_submit.lua", "w")
f:write([[
return {
  slurm_job_submit = function(job_desc, part_list, submit_uid)
    return slurm.SUCCESS
  end
}
]])
f:close()

-- Mock the slurm global before loading the plugin.
local logged = {}
_G.slurm = {
  log_info = function(msg) table.insert(logged, msg) end,
  SUCCESS = 0,
}

-- Point the plugin at the temporary module directory.
_G.modules_dir = test_modules_dir
package.path = package.path .. ";" .. test_modules_dir .. "/?.lua"

-- Load the plugin under test.
dofile("../job_submit.lua")

local function assert_eq(got, expected, msg)
  if got ~= expected then
    error(string.format("%s: expected %s, got %s", msg, tostring(expected), tostring(got)))
  end
end

local function contains(haystack, needle)
  for _, v in ipairs(haystack) do
    if v:find(needle, 1, true) then
      return true
    end
  end
  return false
end

-- Exercise the modify path with a module that lacks slurm_job_modify.
local ret = slurm_job_modify({}, {}, {}, 0)
assert_eq(ret, slurm.SUCCESS, "modify path should return SUCCESS when module lacks slurm_job_modify")
assert(contains(logged, "lacks slurm_job_modify"), "expected skip log message for missing slurm_job_modify")

-- Sanity check: submit path still works for the same module.
ret = slurm_job_submit({}, {}, 0)
assert_eq(ret, slurm.SUCCESS, "submit path should still return SUCCESS")

-- Cleanup.
