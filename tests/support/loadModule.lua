--- Load one addon module with WoW-style arguments into a fresh test namespace.
--- @param moduleName string Module filename without its .lua extension.
--- @return table module The entry registered under that name.
return function(moduleName)
    local addon = {}
    local chunk = assert(loadfile("src/" .. moduleName .. ".lua"))
    chunk("Healrow", addon)
    return addon[moduleName]
end
