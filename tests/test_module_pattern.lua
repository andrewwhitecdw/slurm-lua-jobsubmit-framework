-- Regression test for the module filename pattern.

local pattern = "([0-9a-zA-Z_-]+)%.lua$"

local function check(fname, expected_modname)
    local _, _, modname = string.find(fname, pattern)
    assert(modname == expected_modname,
           "match failed for " .. fname .. ": got " .. tostring(modname) ..
           ", expected " .. tostring(expected_modname))
end

-- Positive cases
check("foo.lua", "foo")
check("my_mod-1.lua", "my_mod-1")
check("/etc/slurm/lua_job_submit_d/bar.lua", "bar")

-- Negative cases: must not match without a real .lua extension
check("bad_mod_lua", nil)
check("script.luax", nil)
check("file.lua.txt", nil)
check("no_extension", nil)

