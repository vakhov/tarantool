local ulid = require("ulid")
local luzer = require("luzer")

local function TestOneInput(buf)
  local ok, res = pcall(ulid.frombin, buf)
  if ok then
    assert(res ~= nil)
    assert(ulid.is_ulid(res))
    assert(res:str())
  end
end

local args = {
  artifact_prefix = "ulid_frombin_",
}
luzer.Fuzz(TestOneInput, nil, args)
