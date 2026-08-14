#!/usr/bin/env lua
-- Regression test: id -Gn output parsing must include the first UNIX group.

-- Mock the slurm globals used by the plugin.
_G.slurm = {
  log_user = function(...) end,
  log_info = function(...) end,
  SUCCESS = 0,
  ESLURM_INVALID_ACCOUNT = 1,
}

local auto_onboard = dofile("lua_job_submit_d/available/auto_onboard.lua")

-- Set up a temporary map file and home directory for the test user.
local tmpdir = os.tmpname()
os.remove(tmpdir)
os.execute("mkdir -p " .. tmpdir .. "/testuser")

local map_file = tmpdir .. "/onboard_map"
local f = io.open(map_file, "w")
f:write("primary=account1\n")
f:write("secondary=account2\n")
f:close()

auto_onboard.map_file = map_file
auto_onboard.home_dir = tmpdir
auto_onboard.prefix = "/usr/bin"

-- Intercept commands so we do not run real id/sacctmgr.
local calls = {}
auto_onboard.call_command = function(cmd)
  table.insert(calls, cmd)
  if cmd:match("^id %-Gn ") then
    return "true", "primary secondary"
  elseif cmd:match("^/usr/bin/sacctmgr add ") then
    return "true", "ok"
  end
  return "true", ""
end

local job_desc = { user_name = "testuser", account = "account1" }
local rc = auto_onboard.slurm_job_submit(job_desc, nil, 0)
assert(rc == slurm.SUCCESS, "expected SUCCESS, got " .. tostring(rc))

local sacct_call
for _, c in ipairs(calls) do
  if c:match("^/usr/bin/sacctmgr add ") then
    sacct_call = c
    break
  end
end
assert(sacct_call, "expected sacctmgr add call")
assert(sacct_call:match("account1"), "first UNIX group must map to account1, got: " .. sacct_call)
assert(sacct_call:match("account2"), "second UNIX group must map to account2, got: " .. sacct_call)

print("test_first_group_parsed: OK")

