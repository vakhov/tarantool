local t = require('luatest')
local g = t.group('ulid-yaml')

local server = require('luatest.server')

g.before_all(function(cg)
    cg.server = server:new({alias = 'ulid_yaml'})
    cg.server:start()
end)

g.after_all(function(cg)
    cg.server:drop()
end)

g.test_yaml_encode_decode_ulid_scalar = function(cg)
    cg.server:exec(function()
        local ulid = require('ulid')
        local yaml = require('yaml')

        local u = ulid.new()
        local dumped = yaml.encode({u = u})
        local loaded = yaml.decode(dumped)

        t.assert_equals(type(loaded.u), 'string')
        t.assert_equals(loaded.u, tostring(u))

        local dumped_null = yaml.encode({u = ulid.NULL})
        local loaded_null = yaml.decode(dumped_null)
        t.assert_equals(type(loaded_null.u), 'string')
        t.assert_equals(loaded_null.u, tostring(ulid.NULL))
    end)
end

g.test_yaml_encode_tuple_with_ulid = function(cg)
    cg.server:exec(function()
        local ulid = require('ulid')
        local yaml = require('yaml')

        local u = ulid.new()
        local tup = box.tuple.new({1, u, 'v'})

        local dumped = yaml.encode(tup)
        local decoded = yaml.decode(dumped)

        -- YAML does not preserve MsgPack ext, so ulid becomes a string.
        -- A tuple usually decodes as an array-like Lua table.
        t.assert_equals(type(decoded), 'table')
        t.assert_equals(decoded[1], 1)
        t.assert_equals(type(decoded[2]), 'string')
        t.assert_equals(decoded[2], tostring(u))
        t.assert_equals(decoded[3], 'v')
    end)
end

g.test_yaml_encode_space_tuple_with_ulid = function(cg)
    cg.server:exec(function()
        box.cfg{}

        local ulid = require('ulid')
        local yaml = require('yaml')

        pcall(function() box.space.t_ulid_yaml:drop() end)

        local s = box.schema.space.create('t_ulid_yaml', {
            format = {
                {name = 'id', type = 'unsigned'},
                {name = 'u', type = 'ulid'},
                {name = 'v', type = 'string'},
            }
        })
        s:create_index('pk', {parts = {{field = 1, type = 'unsigned'}}})

        local u = ulid.new()
        local row = s:insert({1, u, 'ok'})

        local dumped = yaml.encode(row)
        local decoded = yaml.decode(dumped)

        t.assert_equals(decoded[1], 1)
        t.assert_equals(type(decoded[2]), 'string')
        t.assert_equals(decoded[2], tostring(u))
        t.assert_equals(decoded[3], 'ok')

        s:drop()
    end)
end
