local t = require('luatest')
local g = t.group('ulid-json')

local server = require('luatest.server')

g.before_all(function(cg)
    cg.server = server:new({alias = 'ulid_json'})
    cg.server:start()
end)

g.after_all(function(cg)
    cg.server:drop()
end)

g.test_json_encode_decode_ulid_scalar = function(cg)
    cg.server:exec(function()
        local ulid = require('ulid')
        local json = require('json')

        local u = ulid.new()
        local dumped = json.encode({u = u})
        local loaded = json.decode(dumped)

        t.assert_equals(type(loaded.u), 'string')
        t.assert_equals(loaded.u, tostring(u))

        local dumped_null = json.encode({u = ulid.NULL})
        local loaded_null = json.decode(dumped_null)

        t.assert_equals(type(loaded_null.u), 'string')
        t.assert_equals(loaded_null.u, tostring(ulid.NULL))
    end)
end

g.test_json_encode_tuple_with_ulid = function(cg)
    cg.server:exec(function()
        local ulid = require('ulid')
        local json = require('json')

        local u = ulid.new()
        local tup = box.tuple.new({1, u, 'v'})

        local dumped = json.encode(tup)
        local decoded = json.decode(dumped)

        -- Tuples are encoded as JSON arrays.
        t.assert_equals(type(decoded), 'table')
        t.assert_equals(decoded[1], 1)
        t.assert_equals(type(decoded[2]), 'string')
        t.assert_equals(decoded[2], tostring(u))
        t.assert_equals(decoded[3], 'v')
    end)
end

g.test_json_encode_space_tuple_with_ulid = function(cg)
    cg.server:exec(function()
        local ulid = require('ulid')
        local json = require('json')

        pcall(function() box.space.t_ulid_json:drop() end)

        local s = box.schema.space.create('t_ulid_json', {
            format = {
                {name = 'id', type = 'unsigned'},
                {name = 'u', type = 'ulid'},
                {name = 'v', type = 'string'},
            }
        })
        s:create_index('pk', {parts = {{field = 1, type = 'unsigned'}}})

        local u = ulid.new()
        local row = s:insert({1, u, 'ok'})

        local dumped = json.encode(row)
        local decoded = json.decode(dumped)

        t.assert_equals(decoded[1], 1)
        t.assert_equals(type(decoded[2]), 'string')
        t.assert_equals(decoded[2], tostring(u))
        t.assert_equals(decoded[3], 'ok')

        s:drop()
    end)
end
