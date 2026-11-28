return function(moduleName)
    local addon = {}
    local chunk = assert(loadfile("src/" .. moduleName .. ".lua"))
    chunk("Healrow", addon)
    return addon[moduleName]
end
