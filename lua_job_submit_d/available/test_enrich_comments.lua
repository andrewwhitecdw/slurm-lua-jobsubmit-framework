-- SPDX-FileCopyrightText: Copyright (c) 2024-2025 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
-- SPDX-License-Identifier: Apache-2.0

local enrich = dofile('enrich_comments.lua')

local function assert_json(input, expected)
  local got = enrich.to_json(input)
  assert(got == expected, string.format('expected %q, got %q', expected, got))
end

-- Escape double quotes in values
assert_json({dependency = 'job"123'}, '{"dependency": "job\\"123"}')

-- Escape backslashes to avoid invalid JSON escape sequences
assert_json({dependency = 'job\\123'}, '{"dependency": "job\\\\123"}')

-- Escape combination of backslash and quote
assert_json({dependency = 'job\\"123'}, '{"dependency": "job\\\\\\"123"}')

